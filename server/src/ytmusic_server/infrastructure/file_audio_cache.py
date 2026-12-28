"""Audio des titres déjà lus, gardé dans un dossier du serveur (US-PLAYER-11, ADR 0033).

Un fichier par titre, format et qualité ; sa date de modification est celle de la dernière
lecture. Le dossier fait foi : rien n'est retenu en mémoire, sauf les relais en cours. Seuls
les fichiers nommés par ce cache sont comptés ou supprimés. Un seul processus par dossier."""

import os
import re
import shutil
from collections.abc import Callable, Iterator
from contextlib import suppress
from pathlib import Path
from threading import Lock
from typing import Final

from ytmusic_server.domain.streams import (
    AudioFormat,
    AudioStream,
    ByteRange,
    KeptAudio,
    VideoId,
    YouTubeUnavailableError,
)
from ytmusic_server.infrastructure.audio_cache_file import (
    HEADER_BYTES,
    AudioCacheWriter,
    read_audio,
    read_kept,
)

FREE_SPACE_MARGIN: Final = 1_000_000_000
_NAME: Final = re.compile(r"[0-9a-f]{22}\.(webm|mp4)\.(low|normal|high)\.audio(?P<part>\.part)?")


def _free_space(folder: Path) -> int:
    return shutil.disk_usage(folder).free


class FileAudioCache:
    """Implémente `AudioCache`."""

    def __init__(
        self,
        folder: Path,
        limit: int,
        *,
        margin: int = FREE_SPACE_MARGIN,
        free: Callable[[Path], int] = _free_space,
    ) -> None:
        """Ouvre [folder], [limit] octets au plus. Lève `OSError` s'il est inutilisable."""
        self.folder = folder
        self.limit = limit
        self._margin = margin
        self._free = free
        self._relayed: dict[str, int] = {}
        self._lock = Lock()
        folder.mkdir(mode=0o700, parents=True, exist_ok=True)
        for path in self._files(part=True):
            path.unlink(missing_ok=True)
        self._evict(sum(size for _, size, _ in self._kept()) - limit)

    def find(self, video_id: VideoId, audio_format: AudioFormat) -> KeptAudio | None:
        path = self._path(video_id, audio_format)
        try:
            kept = read_kept(path)
        except OSError:
            return None
        if kept is None:
            with suppress(OSError):
                path.unlink()
        return kept

    def read(
        self, video_id: VideoId, audio_format: AudioFormat, byte_range: ByteRange
    ) -> Iterator[bytes]:
        path = self._path(video_id, audio_format)
        try:
            file = path.open("rb")
        except OSError:
            raise YouTubeUnavailableError("The kept audio is gone") from None
        with suppress(OSError):
            os.utime(path)
        return read_audio(file, byte_range)

    def record(
        self,
        video_id: VideoId,
        audio_format: AudioFormat,
        stream: AudioStream,
        chunks: Iterator[bytes],
    ) -> Iterator[bytes]:
        path = self._path(video_id, audio_format)
        writer = self._begin(path, stream)
        if writer is None:
            yield from chunks
            return
        published = False
        try:
            for chunk in chunks:
                if not published:
                    writer.write(chunk)
                    # Publié avant de rendre la fin : le client peut fermer dès qu'il l'a reçue.
                    published = writer.complete and self._publish(writer, path)
                yield chunk
        finally:
            if not published:
                writer.discard()
                with self._lock:
                    del self._relayed[path.name]

    def _publish(self, writer: AudioCacheWriter, path: Path) -> bool:
        """Le titre passe d'un coup des relais en cours aux titres gardés : compté une fois."""
        with self._lock:
            try:
                writer.publish(path)
            except OSError:
                return False
            del self._relayed[path.name]
            return True

    def _path(self, video_id: VideoId, audio_format: AudioFormat) -> Path:
        """Identifiant en hexadécimal : Windows confond majuscules et minuscules."""
        name = f"{video_id.value.encode().hex()}.{audio_format.container}.{audio_format.quality}"
        return self.folder / f"{name}.audio"

    def _begin(self, path: Path, stream: AudioStream) -> AudioCacheWriter | None:
        """Réserve la place du titre ; None s'il n'y en a pas ou s'il est déjà en cours."""
        size = stream.size + HEADER_BYTES
        with self._lock:
            try:
                if path.name in self._relayed or not self._make_room(size):
                    return None
                writer = AudioCacheWriter(path.with_name(f"{path.name}.part"), stream)
            except OSError:
                return None
            self._relayed[path.name] = size
            return writer

    def _make_room(self, incoming: int) -> bool:
        """Les relais en cours comptent entiers : ni la limite ni la marge ne sont franchies."""
        needed = incoming + sum(self._relayed.values())
        used = sum(size for _, size, _ in self._kept())
        return self._evict(
            max(used + needed - self.limit, self._margin + needed - self._free(self.folder))
        )

    def _evict(self, excess: int) -> bool:
        """Libère [excess] octets, les titres lus il y a le plus longtemps d'abord ; ne supprime
        rien si la taille de tous les titres gardés n'y suffit pas."""
        kept = sorted(self._kept(), key=lambda entry: entry[2])
        if sum(size for _, size, _ in kept) < excess:
            return False
        for path, size, _ in kept:
            if excess <= 0:
                break
            # Windows refuse de supprimer un titre en cours de lecture : au suivant.
            with suppress(OSError):
                path.unlink()
                excess -= size
        return excess <= 0

    def _kept(self) -> list[tuple[Path, int, float]]:
        """Titres gardés : fichier, taille, dernière lecture."""
        entries = []
        for path in self._files(part=False):
            with suppress(OSError):
                stat = path.stat()
                entries.append((path, stat.st_size, stat.st_mtime))
        return entries

    def _files(self, *, part: bool) -> list[Path]:
        return [
            path
            for path in self.folder.iterdir()
            if (name := _NAME.fullmatch(path.name)) and (name["part"] is not None) == part
        ]
