"""Paroles minutées gardées dans le dossier du cache audio d'un serveur privé (ADR 0040).

Un petit fichier JSON par titre et par langue, celle de la mention de la source ; sa date de
modification est celle de la dernière lecture. Seuls les fichiers nommés par ce cache sont
comptés ou supprimés."""

import os
import re
from contextlib import suppress
from pathlib import Path
from typing import Final
from uuid import uuid4

from pydantic import BaseModel, ValidationError

from ytmusic_server.domain.lyrics import Lyrics, LyricsLine

MAX_ENTRIES: Final = 20_000
_NAME: Final = re.compile(r"[0-9a-f]+\.[a-z]+\.lyrics(\.[0-9a-f]{32}\.part)?")


class _Line(BaseModel):
    text: str
    start: int


class _File(BaseModel):
    lines: list[_Line]
    source: str | None


class FileLyricsCache:
    """Implémente `LyricsCache`."""

    def __init__(self, folder: Path, *, entries: int = MAX_ENTRIES) -> None:
        self._folder = folder
        self._entries = entries

    def find(self, video_id: str, language: str) -> Lyrics | None:
        path = self._path(video_id, language)
        try:
            lyrics = _read(path.read_bytes())
        except OSError:
            return None
        with suppress(OSError):
            if lyrics is None:
                path.unlink()
            else:
                os.utime(path)
        return lyrics

    def keep(self, video_id: str, language: str, lyrics: Lyrics) -> None:
        path = self._path(video_id, language)
        # Renommé une fois complet : deux demandes simultanées ne se mélangent pas.
        part = path.with_name(f"{path.name}.{uuid4().hex}.part")
        with suppress(OSError):
            try:
                part.write_bytes(_written(lyrics))
                part.replace(path)
            finally:
                part.unlink(missing_ok=True)
            self._evict()

    def _path(self, video_id: str, language: str) -> Path:
        """Identifiant en hexadécimal : Windows confond majuscules et minuscules."""
        return self._folder / f"{video_id.encode().hex()}.{language}.lyrics"

    def _evict(self) -> None:
        """Au-delà de la limite, les paroles lues il y a le plus longtemps partent."""
        files = []
        for path in self._folder.iterdir():
            if _NAME.fullmatch(path.name):
                with suppress(OSError):
                    files.append((path.stat().st_mtime, path))
        files.sort(key=lambda entry: entry[0], reverse=True)
        for _, path in files[self._entries :]:
            with suppress(OSError):
                path.unlink()


def _written(lyrics: Lyrics) -> bytes:
    lines = [_Line(text=line.text, start=line.start_milliseconds or 0) for line in lyrics.lines]
    return _File(lines=lines, source=lyrics.source).model_dump_json().encode()


def _read(content: bytes) -> Lyrics | None:
    """Paroles relues comme une entrée externe ; `None` si le fichier est abîmé."""
    try:
        file = _File.model_validate_json(content)
    except ValidationError:
        return None
    lyrics = Lyrics.of([LyricsLine(line.text, line.start) for line in file.lines], file.source)
    return lyrics if lyrics and lyrics.timed else None
