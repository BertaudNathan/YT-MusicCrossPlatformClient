"""Corps JSON des éléments du catalogue, communs à la recherche et aux pages (contrat
docs/api/openapi.json)."""

from typing import Literal

from pydantic import BaseModel, ConfigDict
from pydantic.alias_generators import to_camel

from ytmusic_server.domain.catalog import (
    AlbumResult,
    ArtistCredit,
    ArtistResult,
    Artwork,
    PlaylistResult,
    SearchResult,
    TrackResult,
)


class CamelModel(BaseModel):
    """Corps JSON en camelCase, comme le contrat."""

    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)


class CreditBody(CamelModel):
    name: str
    artist_id: str | None


class TrackBody(CamelModel):
    kind: Literal["track"] = "track"
    type: Literal["song", "video"]
    video_id: str
    title: str
    artists: list[CreditBody]
    album_title: str | None
    album_id: str | None
    duration_seconds: int | None
    explicit: bool
    artwork: str | None


class AlbumBody(CamelModel):
    kind: Literal["album"] = "album"
    album_id: str
    title: str
    artists: list[CreditBody]
    year: int | None
    explicit: bool
    artwork: str | None


class ArtistBody(CamelModel):
    kind: Literal["artist"] = "artist"
    artist_id: str
    name: str
    artwork: str | None


class PlaylistBody(CamelModel):
    kind: Literal["playlist"] = "playlist"
    playlist_id: str
    title: str
    author: str | None
    artwork: str | None


def result_body(result: SearchResult) -> TrackBody | AlbumBody | ArtistBody | PlaylistBody:
    artwork = url_of(result.artwork)
    match result:
        case TrackResult():
            return track_body(result)
        case AlbumResult():
            return album_body(result)
        case ArtistResult():
            return ArtistBody(artist_id=result.artist_id, name=result.name, artwork=artwork)
        case PlaylistResult():
            return PlaylistBody(
                playlist_id=result.playlist_id,
                title=result.title,
                author=result.author,
                artwork=artwork,
            )


def track_body(track: TrackResult) -> TrackBody:
    return TrackBody(
        type=track.type,
        video_id=track.video_id,
        title=track.title,
        artists=credits_body(track.artists),
        album_title=track.album_title,
        album_id=track.album_id,
        duration_seconds=track.duration_seconds,
        explicit=track.explicit,
        artwork=url_of(track.artwork),
    )


def album_body(album: AlbumResult) -> AlbumBody:
    return AlbumBody(
        album_id=album.album_id,
        title=album.title,
        artists=credits_body(album.artists),
        year=album.year,
        explicit=album.explicit,
        artwork=url_of(album.artwork),
    )


def url_of(artwork: Artwork | None) -> str | None:
    return None if artwork is None else artwork.url


def credits_body(artists: tuple[ArtistCredit, ...]) -> list[CreditBody]:
    return [CreditBody(name=artist.name, artist_id=artist.artist_id) for artist in artists]
