"""Bibliothèque du compte par l'API YouTube Data v3 (ADR 0018) : `playlists.list`, puis les
titres aimés de YouTube Music, playlist `LM` (ADR 0031) ; sans elle, les vidéos aimées de la
catégorie Musique (`videos.list`, `myRating=like`). Une unité de quota par page de 50."""

from collections.abc import Iterator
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
)
from ytmusic_server.infrastructure.youtube_playlist_items import PlaylistItems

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
        self._items = PlaylistItems(self._reader)

    def library(self, access_token: str) -> LibraryOutcome:
        try:
            playlists = self._reader.valid_items(
                "playlists", _PLAYLISTS, access_token, PlaylistResource, MAX_PLAYLISTS // PAGE_SIZE
            )
            liked = self._liked_songs(access_token) or list(self._liked_music(access_token))
        except RejectedError:
            return TokenRejected()
        return Library.of((playlist.playlist() for playlist in playlists), liked)

    def _liked_songs(self, token: str) -> list[LikedTrack]:
        """Titres aimés de YouTube Music, tous genres confondus ; aucun pour un compte sans
        YouTube Music, que Google dit sans cette playlist."""
        try:
            tracks = self._items.tracks(_LIKED_SONGS, token, MAX_LIKED_TRACKS // PAGE_SIZE)
            return [_liked(track) for track in tracks]
        except MissingError:
            return []

    def _liked_music(self, token: str) -> Iterator[LikedTrack]:
        """Vidéos aimées sur YouTube : 1 000 au plus, Google n'en rend pas davantage ; celles
        hors musique sont écartées."""
        videos = self._reader.valid_items(
            "videos", _LIKED, token, _Video, MAX_LIKED_TRACKS // PAGE_SIZE
        )
        return (video.track() for video in videos if _is_music(video))


_PLAYLISTS: Final = {"part": PLAYLIST_PART, "mine": "true"}
_LIKED: Final = {"part": "snippet,contentDetails", "myRating": "like"}

# Playlist « J'aime » de YouTube Music, propre au compte connecté.
_LIKED_SONGS: Final = "LM"


def _liked(track: PlaylistTrack) -> LikedTrack:
    return LikedTrack(
        video_id=track.video_id,
        title=track.title,
        artist=track.artist,
        duration_seconds=track.duration_seconds,
        artwork=track.artwork,
    )


def _is_music(video: _Video) -> bool:
    return video.snippet.category_id == _MUSIC_CATEGORY
