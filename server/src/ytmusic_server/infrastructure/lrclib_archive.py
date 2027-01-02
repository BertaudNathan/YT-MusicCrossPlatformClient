"""Paroles de LRCLIB, base ouverte et sans clé, en repli de YouTube Music (ADR 0039).

LRCLIB reçoit un titre et un artiste, sans rien sur l'utilisateur. Ses paroles sont proposées
par des bénévoles : seules celles du même titre, du même artiste et de la même durée sont
gardées. Une panne n'est qu'un repli en moins."""

import logging
import re
from typing import Final

import httpx2
from pydantic import BaseModel, ValidationError

from ytmusic_server.domain.lyrics import Lyrics, LyricsLine, Song

logger = logging.getLogger(__name__)

LRCLIB_SEARCH_URL: Final = "https://lrclib.net/api/search"
_HEADERS: Final = {"User-Agent": "lyrics-client/1.0"}
_TIMEOUT_SECONDS: Final = 8.0
_DURATION_TOLERANCE: Final = 3
# Invités du titre : « (feat. X) », « (avec X) » selon la langue demandée, ou « ft. X » à la fin.
_GUESTS: Final = re.compile(
    r"\s*[(\[](?:feat|ft|featuring|avec|with|con)\b[^()\[\]]*[)\]]|\s+(?:feat|ft|featuring)\b.*$",
    re.IGNORECASE,
)
_TIMED_LINE: Final = re.compile(r"\[(\d{1,3}):([0-5]\d)(?:[.:](\d{1,3}))?\](.*)")


class _Record(BaseModel):
    trackName: str  # noqa: N815 — noms des champs de LRCLIB
    artistName: str  # noqa: N815
    duration: float
    plainLyrics: str | None = None  # noqa: N815
    syncedLyrics: str | None = None  # noqa: N815

    def is_of(self, song: Song) -> bool:
        return (
            _words(_without_guests(self.trackName)) == _words(_without_guests(song.title))
            and set(_words(song.artist)) <= set(_words(self.artistName))
            and self.distance(song) <= _DURATION_TOLERANCE
        )

    def distance(self, song: Song) -> float:
        return abs(self.duration - song.duration_seconds)


class LrclibArchive:
    """Implémente `LyricsArchive`."""

    def __init__(self, http: httpx2.Client) -> None:
        self._http = http

    def find(self, song: Song, language: str) -> Lyrics | None:
        title = _without_guests(song.title)
        if not _words(title) or not _words(song.artist):
            return None
        source = "Source\xa0: LRCLIB" if language == "fr" else "Source: LRCLIB"
        same = [record for record in self._search(title, song.artist) if record.is_of(song)]
        same.sort(key=lambda record: record.distance(song))
        timed = (Lyrics.of(_timed_lines(record.syncedLyrics or ""), source) for record in same)
        plain = (Lyrics.of(_lines(record.plainLyrics or ""), source) for record in same)
        return next(filter(None, timed), None) or next(filter(None, plain), None)

    def _search(self, title: str, artist: str) -> list[_Record]:
        try:
            response = self._http.get(
                LRCLIB_SEARCH_URL,
                params={"track_name": title, "artist_name": artist},
                headers=_HEADERS,
                timeout=_TIMEOUT_SECONDS,
            )
            response.raise_for_status()
            payload: object = response.json()
        except (httpx2.HTTPError, ValueError) as error:
            # Jamais le message de l'erreur : il contient l'adresse, donc le titre.
            logger.warning("LRCLIB unavailable (%s)", type(error).__name__)
            return []
        return _records(payload)


def _records(payload: object) -> list[_Record]:
    records: list[_Record] = []
    for raw in payload if isinstance(payload, list) else []:
        try:
            records.append(_Record.model_validate(raw))
        except ValidationError:
            continue
    return records


def _without_guests(title: str) -> str:
    return _GUESTS.sub("", title).strip()


def _words(text: str) -> list[str]:
    return re.findall(r"\w+", text.casefold())


def _lines(text: str) -> list[LyricsLine]:
    return [LyricsLine(line) for line in text.splitlines()]


def _timed_lines(text: str) -> list[LyricsLine]:
    """Lignes « [mm:ss.cc] texte » du format LRC ; le reste (en-têtes) est ignoré."""
    found = (_TIMED_LINE.match(line.strip()) for line in text.splitlines())
    return [LyricsLine(match[4], _milliseconds(match)) for match in found if match]


def _milliseconds(match: re.Match[str]) -> int:
    fraction = (match[3] or "").ljust(3, "0")
    return (int(match[1]) * 60 + int(match[2])) * 1000 + int(fraction)
