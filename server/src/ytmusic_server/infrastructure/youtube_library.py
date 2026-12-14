"""Bibliothèque du compte par l'API YouTube Data v3 (ADR 0018) : `playlists.list` et
`videos.list` (`myRating=like`), une unité de quota par page de 50."""

from collections.abc import Iterator
from typing import Final, Literal

import httpx2
from pydantic import BaseModel, ConfigDict, Field, ValidationError
from pydantic.alias_generators import to_camel

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import Artwork
from ytmusic_server.domain.library import (
    MAX_LIKED_TRACKS,
    MAX_PLAYLISTS,
    Library,
    LibraryOutcome,
    LibraryPlaylist,
    LikedTrack,
    artist_of_channel,
    seconds_of,
)
from ytmusic_server.infrastructure.youtube_data_api import (
    HTTP_OK,
    HTTP_UNAUTHORIZED,
    get_json,
    unexpected,
)

_PAGE_SIZE: Final = 50
# Les titres aimés hors musique sont écartés : leurs pages comptent aussi.
_MAX_PAGES: Final = {
    "playlists": MAX_PLAYLISTS // _PAGE_SIZE,
    "videos": MAX_LIKED_TRACKS // _PAGE_SIZE,
}
_MUSIC_CATEGORY: Final = "10"


class _Model(BaseModel):
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)


class _Thumbnail(_Model):
    url: str


class _Thumbnails(_Model):
    default: _Thumbnail | None = None
    medium: _Thumbnail | None = None
    high: _Thumbnail | None = None
    standard: _Thumbnail | None = None
    maxres: _Thumbnail | None = None

    def artwork(self) -> Artwork | None:
        """La plus grande image servie par Google."""
        sizes = (self.maxres, self.standard, self.high, self.medium, self.default)
        found = (Artwork.of(size.url) for size in sizes if size is not None)
        return next((artwork for artwork in found if artwork is not None), None)


class _Snippet(_Model):
    title: str = Field(min_length=1, max_length=500)
    thumbnails: _Thumbnails = _Thumbnails()


class _PlaylistDetails(_Model):
    item_count: int = Field(ge=0)


class _PlaylistStatus(_Model):
    privacy_status: Literal["public", "unlisted", "private"]


class _Playlist(_Model):
    id: str = Field(pattern=r"^[A-Za-z0-9_-]{2,64}$")
    snippet: _Snippet
    content_details: _PlaylistDetails
    status: _PlaylistStatus

    def playlist(self) -> LibraryPlaylist:
        return LibraryPlaylist(
            playlist_id=self.id,
            title=self.snippet.title,
            track_count=self.content_details.item_count,
            visibility=self.status.privacy_status,
            artwork=self.snippet.thumbnails.artwork(),
        )


class _VideoSnippet(_Snippet):
    channel_title: str = Field(default="", max_length=500)
    category_id: str = ""


class _VideoDetails(_Model):
    duration: str = Field(max_length=64)


class _Video(_Model):
    id: str = Field(pattern=r"^[A-Za-z0-9_-]{11}$")
    snippet: _VideoSnippet
    content_details: _VideoDetails

    def track(self) -> LikedTrack:
        return LikedTrack(
            video_id=self.id,
            title=self.snippet.title,
            artist=artist_of_channel(self.snippet.channel_title),
            duration_seconds=seconds_of(self.content_details.duration),
            artwork=self.snippet.thumbnails.artwork(),
        )


class _Page(_Model):
    items: list[object] = []
    next_page_token: str | None = None


class _Rejected(Exception):  # noqa: N818 — signal interne, pas une erreur à journaliser
    """Google refuse le jeton : interrompt la lecture des pages."""


class YouTubeLibrary:
    """Implémente `AccountLibrary` ; un élément mal formé est écarté, pas le reste."""

    def __init__(self, http: httpx2.Client) -> None:
        self._http = http

    def library(self, access_token: str) -> LibraryOutcome:
        try:
            playlists = self._read("playlists", _PLAYLISTS, access_token, _Playlist)
            videos = self._read("videos", _LIKED, access_token, _Video)
        except _Rejected:
            return TokenRejected()
        liked = (video.track() for video in videos if _is_music(video))
        return Library.of((playlist.playlist() for playlist in playlists), liked)

    def _read[M: _Model](
        self, resource: str, params: dict[str, str], token: str, model: type[M]
    ) -> list[M]:
        valid = (_valid(model, raw) for raw in self._items(resource, params, token))
        return [item for item in valid if item is not None]

    def _items(self, resource: str, params: dict[str, str], token: str) -> Iterator[object]:
        page_token: str | None = None
        for _ in range(_MAX_PAGES[resource]):
            page = self._page(resource, _with_page(params, page_token), token)
            yield from page.items
            page_token = page.next_page_token
            if page_token is None:
                return

    def _page(self, resource: str, params: dict[str, str], token: str) -> _Page:
        status, payload = get_json(self._http, resource, params, token)
        if status == HTTP_UNAUTHORIZED:
            raise _Rejected
        if status != HTTP_OK:
            raise unexpected(resource, status, payload)
        try:
            return _Page.model_validate(payload)
        except ValidationError:
            raise unexpected(resource, status, None) from None


_PLAYLISTS: Final = {"part": "snippet,contentDetails,status", "mine": "true"}
_LIKED: Final = {"part": "snippet,contentDetails", "myRating": "like"}


def _with_page(params: dict[str, str], page_token: str | None) -> dict[str, str]:
    paged = {**params, "maxResults": str(_PAGE_SIZE)}
    return paged if page_token is None else {**paged, "pageToken": page_token}


def _valid[M: _Model](model: type[M], raw: object) -> M | None:
    try:
        return model.model_validate(raw)
    except ValidationError:
        return None


def _is_music(video: _Video) -> bool:
    return video.snippet.category_id == _MUSIC_CATEGORY
