"""Route `GET /v1/library` : playlists et titres aimés du compte (US-LIBRARY-01, ADR 0018)."""

from typing import Annotated

from fastapi import APIRouter, Depends, Request

from ytmusic_server.api.bearer import access_token
from ytmusic_server.api.catalog_bodies import CamelModel, CreditBody, url_of
from ytmusic_server.api.problems import ApiProblemError, ProblemCode
from ytmusic_server.application.get_library import GetLibrary
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.library import LibraryPlaylist, LikedTrack, Visibility

router = APIRouter(prefix="/v1", tags=["library"])


class LibraryPlaylistBody(CamelModel):
    playlist_id: str
    title: str
    track_count: int
    visibility: Visibility
    artwork: str | None


class LikedTrackBody(CamelModel):
    video_id: str
    title: str
    artists: list[CreditBody]
    duration_seconds: int | None
    artwork: str | None


class LibraryBody(CamelModel):
    playlists: list[LibraryPlaylistBody]
    liked_tracks: list[LikedTrackBody]


def get_library_use_case(request: Request) -> GetLibrary:
    use_case: GetLibrary = request.app.state.get_library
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
        playlists=[_playlist(playlist) for playlist in library.playlists],
        liked_tracks=[_liked(track) for track in library.liked_tracks],
    )


def _playlist(playlist: LibraryPlaylist) -> LibraryPlaylistBody:
    return LibraryPlaylistBody(
        playlist_id=playlist.playlist_id,
        title=playlist.title,
        track_count=playlist.track_count,
        visibility=playlist.visibility,
        artwork=url_of(playlist.artwork),
    )


def _liked(track: LikedTrack) -> LikedTrackBody:
    artists = [] if track.artist is None else [CreditBody(name=track.artist.name, artist_id=None)]
    return LikedTrackBody(
        video_id=track.video_id,
        title=track.title,
        artists=artists,
        duration_seconds=track.duration_seconds,
        artwork=url_of(track.artwork),
    )
