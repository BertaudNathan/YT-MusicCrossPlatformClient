"""Bibliothèque du compte par l'API YouTube Data v3 (ADR 0018) : `playlists.list` et
`videos.list` (`myRating=like`), une unité de quota par page de 50."""

from typing import Final, Literal

import httpx2
from pydantic import Field

from ytmusic_server.domain.account import TokenRejected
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
from ytmusic_server.infrastructure.youtube_data_pages import (
    PAGE_SIZE,
    DataModel,
    PageReader,
    RejectedError,
    Snippet,
)

_MUSIC_CATEGORY: Final = "10"


class _PlaylistDetails(DataModel):
    item_count: int = Field(ge=0)


class _PlaylistStatus(DataModel):
    privacy_status: Literal["public", "unlisted", "private"]


class _PlaylistSnippet(Snippet):
    description: str = Field(default="", max_length=5000)


class PlaylistResource(DataModel):
    """Playlist telle que `playlists.list` la décrit."""

    id: str = Field(pattern=r"^[A-Za-z0-9_-]{2,64}$")
    snippet: _PlaylistSnippet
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


PLAYLIST_PART: Final = "snippet,contentDetails,status"


class _VideoSnippet(Snippet):
    channel_title: str = Field(default="", max_length=500)
    category_id: str = ""


class _VideoDetails(DataModel):
    duration: str = Field(max_length=64)


class _Video(DataModel):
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


class YouTubeLibrary:
    """Implémente `AccountLibrary` ; un élément mal formé est écarté, pas le reste."""

    def __init__(self, http: httpx2.Client) -> None:
        self._reader = PageReader(http)

    def library(self, access_token: str) -> LibraryOutcome:
        try:
            playlists = self._reader.valid_items(
                "playlists", _PLAYLISTS, access_token, PlaylistResource, MAX_PLAYLISTS // PAGE_SIZE
            )
            # Les titres aimés hors musique sont écartés : leurs pages comptent aussi.
            videos = self._reader.valid_items(
                "videos", _LIKED, access_token, _Video, MAX_LIKED_TRACKS // PAGE_SIZE
            )
        except RejectedError:
            return TokenRejected()
        liked = (video.track() for video in videos if _is_music(video))
        return Library.of((playlist.playlist() for playlist in playlists), liked)


_PLAYLISTS: Final = {"part": PLAYLIST_PART, "mine": "true"}
_LIKED: Final = {"part": "snippet,contentDetails", "myRating": "like"}


def _is_music(video: _Video) -> bool:
    return video.snippet.category_id == _MUSIC_CATEGORY
