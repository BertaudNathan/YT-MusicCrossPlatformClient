"""Titres d'une playlist par l'API YouTube Data v3 (ADR 0018) : `playlists.list`, puis ses
titres (`PlaylistItems`), une unité de quota par page."""

import httpx2

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import MAX_PLAYLIST_TRACKS, PlaylistOutcome, PlaylistPage
from ytmusic_server.infrastructure.youtube_data_pages import (
    PAGE_SIZE,
    MissingError,
    PageReader,
    RejectedError,
)
from ytmusic_server.infrastructure.youtube_library import PLAYLIST_PART, PlaylistResource
from ytmusic_server.infrastructure.youtube_playlist_items import PlaylistItems


class YouTubePlaylists:
    """Implémente `AccountPlaylists` ; un élément mal formé est écarté, pas le reste."""

    def __init__(self, http: httpx2.Client) -> None:
        self._reader = PageReader(http)
        self._items = PlaylistItems(self._reader)

    def playlist(self, access_token: str, playlist_id: str) -> PlaylistOutcome:
        try:
            params = {"part": PLAYLIST_PART, "id": playlist_id}
            found = self._reader.valid_items(
                "playlists", params, access_token, PlaylistResource, max_pages=1
            )
            if not found:
                return CatalogItemNotFound()
            tracks = list(
                self._items.tracks(playlist_id, access_token, MAX_PLAYLIST_TRACKS // PAGE_SIZE)
            )
        except RejectedError:
            return TokenRejected()
        except MissingError:
            return CatalogItemNotFound()
        return PlaylistPage.of(found[0].playlist(), tracks, found[0].snippet.description)
