"""Cas d'usage : lancer la radio d'un titre ou d'un artiste (US-HOME-02).

Comme la recherche : jeton vérifié d'abord, puis radio demandée sans compte (ADR 0010)."""

from ytmusic_server.domain.account import TokenRejected, TokenVerifier
from ytmusic_server.domain.radio import RadioOutcome, RadioSource


class StartTrackRadio:
    def __init__(self, verifier: TokenVerifier, radios: RadioSource) -> None:
        self._verifier = verifier
        self._radios = radios

    def __call__(self, access_token: str, video_id: str, language: str) -> RadioOutcome:
        if isinstance(self._verifier.verify(access_token), TokenRejected):
            return TokenRejected()
        return self._radios.of_track(video_id, language)


class StartArtistRadio:
    def __init__(self, verifier: TokenVerifier, radios: RadioSource) -> None:
        self._verifier = verifier
        self._radios = radios

    def __call__(self, access_token: str, artist_id: str, language: str) -> RadioOutcome:
        if isinstance(self._verifier.verify(access_token), TokenRejected):
            return TokenRejected()
        return self._radios.of_artist(artist_id, language)
