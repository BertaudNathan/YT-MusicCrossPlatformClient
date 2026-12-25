"""Routes `PUT` et `DELETE /v1/playlists/{playlistId}/tracks/{videoId}` (ajouter un titre,
US-PLAYLIST-02, ou le retirer, US-PLAYLIST-03) et `PUT …/position` (le déplacer), ADR 0024 et
0025."""

from typing import Annotated, Final

from fastapi import APIRouter, Depends, Path, Query, Request, Response
from pydantic import Field

from ytmusic_server.api.bearer import access_token
from ytmusic_server.api.catalog_bodies import CamelModel
from ytmusic_server.api.playlist_write_routes import PlaylistIdPath, edited
from ytmusic_server.application.arrange_playlist import (
    AddPlaylistTrack,
    MovePlaylistTrack,
    RemovePlaylistTrack,
)

router = APIRouter(prefix="/v1/playlists/{playlistId}/tracks/{videoId}", tags=["library"])
_VIDEO_ID: Final = r"^[A-Za-z0-9_-]{11}$"
type _VideoId = Annotated[str, Path(alias="videoId", pattern=_VIDEO_ID)]


class PlaylistTrackPositionBody(CamelModel):
    # Comme le contrat (`additionalProperties: false`) : un champ inconnu est refusé.
    model_config = CamelModel.model_config | {"extra": "forbid"}

    after: Annotated[str, Field(pattern=_VIDEO_ID)] | None


def get_add_playlist_track(request: Request) -> AddPlaylistTrack:
    use_case: AddPlaylistTrack = request.app.state.add_playlist_track
    return use_case


def get_remove_playlist_track(request: Request) -> RemovePlaylistTrack:
    use_case: RemovePlaylistTrack = request.app.state.remove_playlist_track
    return use_case


def get_move_playlist_track(request: Request) -> MovePlaylistTrack:
    use_case: MovePlaylistTrack = request.app.state.move_playlist_track
    return use_case


# Bloquantes (httpx2) : FastAPI les exécute hors de la boucle d'évènements.


@router.put("", status_code=204)
def add_playlist_track(
    token: Annotated[str, Depends(access_token)],
    playlist_id: PlaylistIdPath,
    video_id: _VideoId,
    use_case: Annotated[AddPlaylistTrack, Depends(get_add_playlist_track)],
) -> Response:
    return edited(use_case(token, playlist_id, video_id))


@router.delete("", status_code=204)
def remove_playlist_track(
    token: Annotated[str, Depends(access_token)],
    playlist_id: PlaylistIdPath,
    video_id: _VideoId,
    use_case: Annotated[RemovePlaylistTrack, Depends(get_remove_playlist_track)],
    keep: Annotated[int, Query(ge=0, le=999)] = 0,
) -> Response:
    return edited(use_case(token, playlist_id, video_id, keep=keep))


@router.put("/position", status_code=204)
def move_playlist_track(
    token: Annotated[str, Depends(access_token)],
    playlist_id: PlaylistIdPath,
    video_id: _VideoId,
    body: PlaylistTrackPositionBody,
    use_case: Annotated[MovePlaylistTrack, Depends(get_move_playlist_track)],
) -> Response:
    return edited(use_case(token, playlist_id, video_id, after=body.after))
