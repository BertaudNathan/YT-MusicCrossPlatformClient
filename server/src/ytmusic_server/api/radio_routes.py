"""Routes `GET /v1/tracks/{videoId}/radio` et `GET /v1/artists/{artistId}/radio` : titres
proches d'un titre ou d'un artiste (US-HOME-02), demandés sans compte à YouTube Music
(ADR 0010)."""

from typing import Annotated, Final

from fastapi import APIRouter, Depends, Header, Path, Request

from ytmusic_server.api.bearer import access_token
from ytmusic_server.api.catalog_bodies import CamelModel, TrackBody, track_body
from ytmusic_server.api.page_routes import ARTIST_ID, found, use_case_of
from ytmusic_server.api.search_routes import language_of
from ytmusic_server.application.start_radio import StartArtistRadio, StartTrackRadio
from ytmusic_server.domain.radio import Radio

router = APIRouter(prefix="/v1", tags=["catalog"])
_VIDEO_ID: Final = r"^[A-Za-z0-9_-]{11}$"


class RadioBody(CamelModel):
    tracks: list[TrackBody]


def get_start_track_radio(request: Request) -> StartTrackRadio:
    return use_case_of(request, "start_track_radio", StartTrackRadio)


def get_start_artist_radio(request: Request) -> StartArtistRadio:
    return use_case_of(request, "start_artist_radio", StartArtistRadio)


@router.get("/tracks/{videoId}/radio", response_model_by_alias=True)
def get_track_radio(
    token: Annotated[str, Depends(access_token)],
    video_id: Annotated[str, Path(alias="videoId", pattern=_VIDEO_ID)],
    use_case: Annotated[StartTrackRadio, Depends(get_start_track_radio)],
    accept_language: Annotated[str, Header(max_length=256)] = "",
) -> RadioBody:
    """Bloquant (ytmusicapi) : FastAPI l'exécute hors de la boucle d'évènements."""
    return _body(found(use_case(token, video_id, language_of(accept_language))))


@router.get("/artists/{artistId}/radio", response_model_by_alias=True)
def get_artist_radio(
    token: Annotated[str, Depends(access_token)],
    artist_id: Annotated[str, Path(alias="artistId", pattern=ARTIST_ID)],
    use_case: Annotated[StartArtistRadio, Depends(get_start_artist_radio)],
    accept_language: Annotated[str, Header(max_length=256)] = "",
) -> RadioBody:
    """Bloquant (ytmusicapi) : FastAPI l'exécute hors de la boucle d'évènements."""
    return _body(found(use_case(token, artist_id, language_of(accept_language))))


def _body(radio: Radio) -> RadioBody:
    return RadioBody(tracks=[track_body(track) for track in radio.tracks])
