"""Cas d'usage : lire les paroles d'un titre (US-LYRICS-01).

Comme la recherche : jeton vérifié d'abord, puis paroles demandées sans compte (ADR 0010). Une
autre archive complète YouTube Music (ADR 0039)."""

from ytmusic_server.domain.account import TokenRejected, TokenVerifier
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.lyrics import (
    LyricsArchive,
    LyricsOutcome,
    LyricsSource,
    NoLyrics,
)


class ReadLyrics:
    def __init__(
        self, verifier: TokenVerifier, lyrics: LyricsSource, archive: LyricsArchive
    ) -> None:
        self._verifier = verifier
        self._lyrics = lyrics
        self._archive = archive

    def __call__(self, access_token: str, video_id: str, language: str) -> LyricsOutcome:
        if isinstance(self._verifier.verify(access_token), TokenRejected):
            return TokenRejected()
        outcome = self._lyrics.of_track(video_id, language)
        if not isinstance(outcome, NoLyrics):
            return outcome
        found = None if outcome.song is None else self._archive.find(outcome.song, language)
        return found or CatalogItemNotFound()
