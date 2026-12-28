"""Fichier d'un titre gardé : un en-tête de taille fixe (type, taille, SHA-256), puis l'audio.

L'en-tête est écrit en dernier : un fichier interrompu ou abîmé n'est jamais servi."""

import hashlib
import json
from collections.abc import Iterator
from contextlib import suppress
from pathlib import Path
from typing import BinaryIO, Final

from ytmusic_server.domain.streams import AudioStream, ByteRange, KeptAudio, YouTubeUnavailableError

HEADER_BYTES: Final = 256
_READ_BYTES: Final = 256 * 1024
_MIME_TYPES: Final = frozenset({"audio/webm", "audio/mp4"})


def read_kept(path: Path) -> KeptAudio | None:
    """Titre gardé dans [path], ou None s'il est abîmé. Lève `OSError` s'il est illisible."""
    with path.open("rb") as file:
        try:
            header = json.loads(file.read(HEADER_BYTES))
            mime_type, size, digest = header["type"], header["size"], header["sha256"]
        except (ValueError, KeyError, TypeError):
            return None
        intact = (
            isinstance(mime_type, str)
            and isinstance(size, int)
            and mime_type in _MIME_TYPES
            and path.stat().st_size == HEADER_BYTES + size
            and hashlib.file_digest(file, "sha256").hexdigest() == digest
        )
    return KeptAudio(size=size, mime_type=mime_type) if intact else None


def read_audio(file: BinaryIO, byte_range: ByteRange) -> Iterator[bytes]:
    """Octets [byte_range] de l'audio ; ferme [file] à la fin."""
    with file:
        try:
            file.seek(HEADER_BYTES + byte_range.start)
            left = byte_range.length
            while left > 0 and (data := file.read(min(left, _READ_BYTES))):
                left -= len(data)
                yield data
        except OSError:
            raise YouTubeUnavailableError("The kept audio could not be read") from None


class AudioCacheWriter:
    """Écrit un titre à mesure de son relais. Une erreur du disque l'abandonne sans bruit :
    le relais continue."""

    def __init__(self, path: Path, stream: AudioStream) -> None:
        """Lève `OSError` si le fichier ne peut pas être créé."""
        self.path = path
        self._stream = stream
        self._digest = hashlib.sha256()
        self._written = 0
        self._failed = False
        self._file = path.open("wb")
        self._file.write(b" " * HEADER_BYTES)

    @property
    def complete(self) -> bool:
        return not self._failed and self._written == self._stream.size

    def write(self, data: bytes) -> None:
        self._written += len(data)
        if self._failed or self._written > self._stream.size:
            self._failed = True
            return
        try:
            self._file.write(data)
            self._digest.update(data)
        except OSError:
            self._failed = True

    def publish(self, path: Path) -> None:
        """Rend le titre servable sous [path]. Lève `OSError` si le disque refuse."""
        header = {
            "type": self._stream.mime_type,
            "size": self._stream.size,
            "sha256": self._digest.hexdigest(),
        }
        self._file.seek(0)
        self._file.write(json.dumps(header).encode().ljust(HEADER_BYTES))
        self._file.close()
        self.path.replace(path)

    def discard(self) -> None:
        """Ferme et supprime le fichier provisoire ; sans effet une fois publié."""
        with suppress(OSError):
            self._file.close()
        with suppress(OSError):
            self.path.unlink(missing_ok=True)
