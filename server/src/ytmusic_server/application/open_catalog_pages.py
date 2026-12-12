"""Cas d'usage : ouvrir la page d'un album ou d'un artiste (US-LIBRARY-05).

Comme la recherche : jeton vérifié d'abord, puis page demandée sans compte (ADR 0010)."""

from ytmusic_server.domain.account import TokenRejected, TokenVerifier
from ytmusic_server.domain.catalog import AlbumOutcome, ArtistOutcome, Catalog


class OpenAlbum:
    def __init__(self, verifier: TokenVerifier, catalog: Catalog) -> None:
        self._verifier = verifier
        self._catalog = catalog

    def __call__(self, access_token: str, album_id: str, language: str) -> AlbumOutcome:
        if isinstance(self._verifier.verify(access_token), TokenRejected):
            return TokenRejected()
        return self._catalog.album(album_id, language)


class OpenArtist:
    def __init__(self, verifier: TokenVerifier, catalog: Catalog) -> None:
        self._verifier = verifier
        self._catalog = catalog

    def __call__(self, access_token: str, artist_id: str, language: str) -> ArtistOutcome:
        if isinstance(self._verifier.verify(access_token), TokenRejected):
            return TokenRejected()
        return self._catalog.artist(artist_id, language)
