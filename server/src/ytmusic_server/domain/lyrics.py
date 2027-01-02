"""Paroles d'un titre, ligne par ligne (US-LYRICS-01)."""

from collections.abc import Iterable
from dataclasses import dataclass, replace
from itertools import pairwise
from typing import Final, Protocol

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound

MAX_LYRICS_LINES: Final = 1000
MAX_LINE_LENGTH: Final = 500


@dataclass(frozen=True, slots=True)
class LyricsLine:
    """Ligne de paroles ; un texte vide sépare deux couplets."""

    text: str
    start_milliseconds: int | None = None


@dataclass(frozen=True, slots=True)
class Lyrics:
    """Toutes les lignes sont minutées, dans l'ordre du titre, ou aucune."""

    lines: tuple[LyricsLine, ...]
    source: str | None
    """Mention de la source, à afficher avec les paroles."""

    @property
    def timed(self) -> bool:
        return self.lines[0].start_milliseconds is not None

    @classmethod
    def of(cls, lines: Iterable[LyricsLine], source: str | None) -> "Lyrics | None":
        """Lignes nettoyées, 1000 au plus ; `None` si aucune ne contient un mot."""
        kept: list[LyricsLine] = []
        for line in lines:
            text = " ".join(line.text.split())[:MAX_LINE_LENGTH]
            if text or (kept and kept[-1].text):
                kept.append(replace(line, text=text))
        kept = kept[:MAX_LYRICS_LINES]
        if kept and not kept[-1].text:
            kept.pop()
        if not any(character.isalnum() for line in kept for character in line.text):
            return None
        return cls(tuple(kept) if _timed(kept) else _untimed(kept), source)


def _timed(lines: list[LyricsLine]) -> bool:
    starts = [line.start_milliseconds for line in lines if line.start_milliseconds is not None]
    return (
        len(starts) == len(lines)
        and starts[0] >= 0
        and all(before <= after for before, after in pairwise(starts))
    )


def _untimed(lines: list[LyricsLine]) -> tuple[LyricsLine, ...]:
    return tuple(LyricsLine(line.text) for line in lines)


@dataclass(frozen=True, slots=True)
class Song:
    """Ce qui suffit à reconnaître une chanson ailleurs que sur YouTube Music."""

    title: str
    artist: str
    duration_seconds: int


@dataclass(frozen=True, slots=True)
class TrackLyrics:
    """Ce que YouTube Music sait d'un titre : ses paroles, s'il en a, et sa chanson, `None` si
    elle est illisible."""

    lyrics: Lyrics | None
    song: Song | None


type LyricsLookup = TrackLyrics | CatalogItemNotFound
type LyricsOutcome = Lyrics | CatalogItemNotFound | TokenRejected


class LyricsSource(Protocol):
    """Paroles publiques, demandées sans compte (ADR 0010 ; implémenté dans l'infrastructure).

    Lève `OAuthUnavailableError` si YouTube Music est injoignable."""

    def of_track(self, video_id: str, language: str) -> LyricsLookup: ...


class LyricsArchive(Protocol):
    """Autre collection de paroles, pour celles que YouTube Music n'a pas ou ne minute pas
    (ADR 0039)."""

    def find(self, song: Song, language: str) -> Lyrics | None:
        """Paroles de cette chanson et d'aucune autre ; `None` si elle manque ou si l'archive
        ne répond pas."""
        ...


class LyricsCache(Protocol):
    """Paroles minutées déjà lues, gardées par un serveur privé (ADR 0040), sans lien avec un
    compte. Aucune panne n'empêche de lire des paroles."""

    def find(self, video_id: str, language: str) -> Lyrics | None: ...

    def keep(self, video_id: str, language: str, lyrics: Lyrics) -> None: ...
