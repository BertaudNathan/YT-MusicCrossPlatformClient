"""Cas d'usage : lire les paroles d'un titre (US-LYRICS-01).

Comme la recherche : jeton vérifié d'abord, puis paroles demandées sans compte (ADR 0010). Une
autre archive complète YouTube Music (ADR 0039). Un serveur privé garde les paroles minutées
(ADR 0040) ; les autres sont redemandées, car leur minutage peut encore arriver."""

from ytmusic_server.domain.account import TokenRejected, TokenVerifier
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.lyrics import (
    Lyrics,
    LyricsArchive,
    LyricsCache,
    LyricsOutcome,
    LyricsSource,
)


class ReadLyrics:
    def __init__(
        self,
        verifier: TokenVerifier,
        lyrics: LyricsSource,
        archive: LyricsArchive,
        cache: LyricsCache | None = None,
    ) -> None:
        self._verifier = verifier
        self._lyrics = lyrics
        self._archive = archive
        self._cache = cache

    def __call__(self, access_token: str, video_id: str, language: str) -> LyricsOutcome:
        if isinstance(self._verifier.verify(access_token), TokenRejected):
            return TokenRejected()
        if self._cache and (known := self._cache.find(video_id, language)):
            return known
        read = self._ask(video_id, language)
        if self._cache and isinstance(read, Lyrics) and read.timed:
            self._cache.keep(video_id, language, read)
        return read

    def _ask(self, video_id: str, language: str) -> Lyrics | CatalogItemNotFound:
        outcome = self._lyrics.of_track(video_id, language)
        if isinstance(outcome, CatalogItemNotFound):
            return outcome
        kept = outcome.lyrics
        if outcome.song is None or (kept and kept.timed):
            return kept or CatalogItemNotFound()
        found = self._archive.find(outcome.song, language)
        if kept and not (found and found.timed):
            return kept
        return found or CatalogItemNotFound()
