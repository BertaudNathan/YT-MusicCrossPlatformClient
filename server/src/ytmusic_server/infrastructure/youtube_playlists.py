"""Titres d'une playlist par l'API YouTube Data v3 (ADR 0018) : `playlists.list`, puis par page
de 50 `playlistItems.list` et `videos.list` pour les durées, une unité de quota chacune."""

from collections.abc import Iterator
from concurrent.futures import ThreadPoolExecutor
from typing import Final

import httpx2
from pydantic import Field

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import (
    ITEM_ID,
    MAX_PLAYLIST_TRACKS,
    PlaylistOutcome,
    PlaylistPage,
    PlaylistTrack,
    artist_of_channel,
    seconds_of,
)
from ytmusic_server.infrastructure.youtube_data_pages import (
    PAGE_SIZE,
    DataModel,
    MissingError,
    PageReader,
    RejectedError,
    Snippet,
    valid_list,
)
from ytmusic_server.infrastructure.youtube_library import PLAYLIST_PART, PlaylistResource

_VIDEO_ID: Final = r"^[A-Za-z0-9_-]{11}$"
_DURATION_READERS: Final = 4


class _ItemSnippet(Snippet):
    # Absent des vidéos supprimées ou privées.
    video_owner_channel_title: str = Field(default="", max_length=500)


class _ItemDetails(DataModel):
    video_id: str = Field(pattern=_VIDEO_ID)


class _Item(DataModel):
    id: str = Field(pattern=ITEM_ID)
    snippet: _ItemSnippet
    content_details: _ItemDetails

    def track(self, duration_seconds: int | None) -> PlaylistTrack:
        return PlaylistTrack(
            video_id=self.content_details.video_id,
            item_id=self.id,
            title=self.snippet.title,
            artist=artist_of_channel(self.snippet.video_owner_channel_title),
            duration_seconds=duration_seconds,
            artwork=self.snippet.thumbnails.artwork(),
        )


class _Duration(DataModel):
    duration: str = Field(max_length=64)


class _Video(DataModel):
    id: str = Field(pattern=_VIDEO_ID)
    content_details: _Duration


class YouTubePlaylists:
    """Implémente `AccountPlaylists` ; un élément mal formé est écarté, pas le reste."""

    def __init__(self, http: httpx2.Client) -> None:
        self._reader = PageReader(http)

    def playlist(self, access_token: str, playlist_id: str) -> PlaylistOutcome:
        try:
            params = {"part": PLAYLIST_PART, "id": playlist_id}
            found = self._reader.valid_items(
                "playlists", params, access_token, PlaylistResource, max_pages=1
            )
            if not found:
                return CatalogItemNotFound()
            tracks = list(self._tracks(playlist_id, access_token))
        except RejectedError:
            return TokenRejected()
        except MissingError:
            return CatalogItemNotFound()
        return PlaylistPage.of(found[0].playlist(), tracks, found[0].snippet.description)

    def _tracks(self, playlist_id: str, token: str) -> Iterator[PlaylistTrack]:
        params = {"part": "snippet,contentDetails", "playlistId": playlist_id}
        pages = self._reader.pages("playlistItems", params, token, MAX_PLAYLIST_TRACKS // PAGE_SIZE)
        # Chaque page donne accès à la suivante ; les durées, elles, sont lues à côté.
        with ThreadPoolExecutor(_DURATION_READERS) as pool:
            read = [
                (items, pool.submit(self._durations, items, token)) for items in map(_items, pages)
            ]
            for items, reading in read:
                durations = reading.result()
                # Une vidéo supprimée ou privée n'est pas rendue par `videos.list` : omise.
                for item in items:
                    if (video_id := item.content_details.video_id) in durations:
                        yield item.track(durations[video_id])

    def _durations(self, items: list[_Item], token: str) -> dict[str, int | None]:
        if not items:
            return {}
        video_ids = dict.fromkeys(item.content_details.video_id for item in items)
        params = {"part": "contentDetails", "id": ",".join(video_ids)}
        videos = self._reader.valid_items("videos", params, token, _Video, max_pages=1)
        return {video.id: seconds_of(video.content_details.duration) for video in videos}


def _items(page: list[object]) -> list[_Item]:
    return valid_list(_Item, page)
