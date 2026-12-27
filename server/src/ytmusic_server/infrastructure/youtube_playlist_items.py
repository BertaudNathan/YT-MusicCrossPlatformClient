"""Titres d'une playlist par l'API YouTube Data v3 : par page de 50, `playlistItems.list`, puis
`videos.list` pour les durées, une unité de quota chacune (ADR 0018). Partagé par les pages de
playlist et par les titres aimés de YouTube Music (playlist `LM`, ADR 0031)."""

from collections.abc import Iterator
from concurrent.futures import ThreadPoolExecutor
from typing import Final

from pydantic import Field

from ytmusic_server.domain.library import (
    ITEM_ID,
    PlaylistTrack,
    artist_of_channel,
    seconds_of,
)
from ytmusic_server.infrastructure.youtube_data_pages import (
    DataModel,
    PageReader,
    Snippet,
    valid_list,
)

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


class PlaylistItems:
    """Titres lisibles d'une playlist, dans son ordre ; un élément mal formé est écarté."""

    def __init__(self, reader: PageReader) -> None:
        self._reader = reader

    def tracks(self, playlist_id: str, token: str, max_pages: int) -> Iterator[PlaylistTrack]:
        params = {"part": "snippet,contentDetails", "playlistId": playlist_id}
        pages = self._reader.pages("playlistItems", params, token, max_pages)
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
