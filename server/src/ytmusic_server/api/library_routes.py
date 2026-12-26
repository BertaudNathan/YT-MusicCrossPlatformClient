"""Routes `GET /v1/library` (playlists et titres aimés du compte, US-LIBRARY-01),
`PUT` et `DELETE /v1/library/liked-tracks/{videoId}` (aimer un titre, US-LIBRARY-02) et
`GET /v1/playlists/{playlistId}` (titres d'une playlist, US-PLAYLIST-06), ADR 0018."""

from typing import Annotated, Final, Protocol

from fastapi import APIRouter, Depends, Path, Request, Response

from ytmusic_server.api.bearer import access_token
from ytmusic_server.api.catalog_bodies import CamelModel, CreditBody, url_of
from ytmusic_server.api.problems import ApiProblemError, ProblemCode
from ytmusic_server.application.get_library import GetLibrary
from ytmusic_server.application.open_playlist import OpenPlaylist
from ytmusic_server.application.rate_track import RateTrack
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import ArtistCredit, Artwork, CatalogItemNotFound
from ytmusic_server.domain.library import LibraryPlaylist, Visibility
from ytmusic_server.domain.track_credits import TrackCredits

router = APIRouter(prefix="/v1", tags=["library"])
_PLAYLIST_ID: Final = r"^[A-Za-z0-9_-]{2,64}$"
_VIDEO_ID: Final = r"^[A-Za-z0-9_-]{11}$"


class LibraryPlaylistBody(CamelModel):
    playlist_id: str
    title: str
    track_count: int
    visibility: Visibility
    artwork: str | None


class AccountArtistBody(CreditBody):
    """Artiste d'un titre du compte, avec sa photo quand YouTube Music la donne (ADR 0027)."""

    artwork: str | None


class LikedTrackBody(CamelModel):
    video_id: str
    title: str
    artists: list[AccountArtistBody]
    album_title: str | None
    album_id: str | None
    duration_seconds: int | None
    artwork: str | None


class PlaylistTrackBody(LikedTrackBody):
    item_id: str


class LibraryBody(CamelModel):
    playlists: list[LibraryPlaylistBody]
    liked_tracks: list[LikedTrackBody]


class PlaylistPageBody(LibraryPlaylistBody):
    description: str
    tracks: list[PlaylistTrackBody]


def get_library_use_case(request: Request) -> GetLibrary:
    use_case: GetLibrary = request.app.state.get_library
    return use_case


def get_open_playlist(request: Request) -> OpenPlaylist:
    use_case: OpenPlaylist = request.app.state.open_playlist
    return use_case


@router.get("/library", response_model_by_alias=True)
def get_library(
    token: Annotated[str, Depends(access_token)],
    use_case: Annotated[GetLibrary, Depends(get_library_use_case)],
) -> LibraryBody:
    """Bloquant (httpx2) : FastAPI l'exécute hors de la boucle d'évènements."""
    library = use_case(token)
    if isinstance(library, TokenRejected):
        raise ApiProblemError(ProblemCode.TOKEN_REJECTED)
    return LibraryBody(
        playlists=[playlist_body(playlist) for playlist in library.playlists],
        liked_tracks=[_liked(track) for track in library.liked_tracks],
    )


def get_rate_track(request: Request) -> RateTrack:
    use_case: RateTrack = request.app.state.rate_track
    return use_case


type _VideoId = Annotated[str, Path(alias="videoId", pattern=_VIDEO_ID)]


@router.put("/library/liked-tracks/{videoId}", status_code=204)
def like_track(
    token: Annotated[str, Depends(access_token)],
    video_id: _VideoId,
    use_case: Annotated[RateTrack, Depends(get_rate_track)],
) -> Response:
    """Bloquant (httpx2) : FastAPI l'exécute hors de la boucle d'évènements."""
    return _rated(use_case(token, video_id, liked=True))


@router.delete("/library/liked-tracks/{videoId}", status_code=204)
def unlike_track(
    token: Annotated[str, Depends(access_token)],
    video_id: _VideoId,
    use_case: Annotated[RateTrack, Depends(get_rate_track)],
) -> Response:
    """Bloquant (httpx2) : FastAPI l'exécute hors de la boucle d'évènements."""
    return _rated(use_case(token, video_id, liked=False))


def _rated(outcome: object) -> Response:
    if isinstance(outcome, TokenRejected):
        raise ApiProblemError(ProblemCode.TOKEN_REJECTED)
    if isinstance(outcome, CatalogItemNotFound):
        raise ApiProblemError(ProblemCode.NOT_FOUND)
    return Response(status_code=204)


@router.get("/playlists/{playlistId}", response_model_by_alias=True)
def get_playlist(
    token: Annotated[str, Depends(access_token)],
    playlist_id: Annotated[str, Path(alias="playlistId", pattern=_PLAYLIST_ID)],
    use_case: Annotated[OpenPlaylist, Depends(get_open_playlist)],
) -> PlaylistPageBody:
    """Bloquant (httpx2) : FastAPI l'exécute hors de la boucle d'évènements."""
    page = use_case(token, playlist_id)
    if isinstance(page, TokenRejected):
        raise ApiProblemError(ProblemCode.TOKEN_REJECTED)
    if isinstance(page, CatalogItemNotFound):
        raise ApiProblemError(ProblemCode.NOT_FOUND)
    return PlaylistPageBody(
        **playlist_body(page.playlist).model_dump(),
        description=page.description,
        tracks=[
            PlaylistTrackBody(**_liked(track).model_dump(), item_id=track.item_id)
            for track in page.tracks
        ],
    )


def playlist_body(playlist: LibraryPlaylist) -> LibraryPlaylistBody:
    """Corps d'une playlist du compte, comme le contrat le décrit."""
    return LibraryPlaylistBody(
        playlist_id=playlist.playlist_id,
        title=playlist.title,
        track_count=playlist.track_count,
        visibility=playlist.visibility,
        artwork=url_of(playlist.artwork),
    )


class _AccountTrack(Protocol):
    """Titre aimé ou titre d'une playlist : mêmes champs."""

    @property
    def video_id(self) -> str: ...
    @property
    def title(self) -> str: ...
    @property
    def artist(self) -> ArtistCredit | None: ...
    @property
    def duration_seconds(self) -> int | None: ...
    @property
    def artwork(self) -> Artwork | None: ...
    @property
    def credits(self) -> TrackCredits | None: ...


def _liked(track: _AccountTrack) -> LikedTrackBody:
    """Les artistes de YouTube Music, qui ouvrent leur page, plutôt que le nom de la chaîne."""
    credited = track.credits or TrackCredits()
    artists = [
        AccountArtistBody(name=a.name, artist_id=a.artist_id, artwork=url_of(a.artwork))
        for a in credited.artists
    ] or (
        []
        if track.artist is None
        else [AccountArtistBody(name=track.artist.name, artist_id=None, artwork=None)]
    )
    return LikedTrackBody(
        video_id=track.video_id,
        title=track.title,
        artists=artists,
        album_title=credited.album_title,
        album_id=credited.album_id,
        duration_seconds=track.duration_seconds,
        artwork=url_of(track.artwork),
    )
