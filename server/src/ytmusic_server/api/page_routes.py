"""Routes `GET /v1/albums/{albumId}` et `GET /v1/artists/{artistId}` : pages d'un album et
d'un artiste (US-LIBRARY-05), demandées sans compte à YouTube Music (ADR 0010)."""

from typing import Annotated, Final

from fastapi import APIRouter, Depends, Header, Path, Request

from ytmusic_server.api.bearer import access_token
from ytmusic_server.api.catalog_bodies import (
    AlbumBody,
    CamelModel,
    CreditBody,
    TrackBody,
    album_body,
    credits_body,
    track_body,
    url_of,
)
from ytmusic_server.api.problems import ApiProblemError, ProblemCode
from ytmusic_server.api.search_routes import language_of
from ytmusic_server.application.open_catalog_pages import OpenAlbum, OpenArtist
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import AlbumPage, AlbumTrack, CatalogItemNotFound

router = APIRouter(prefix="/v1", tags=["catalog"])
_ALBUM_ID: Final = r"^MPREb_[A-Za-z0-9_-]{1,64}$"
ARTIST_ID: Final = r"^UC[A-Za-z0-9_-]{22}$"


class AlbumTrackBody(CamelModel):
    video_id: str
    title: str
    artists: list[CreditBody]
    track_number: int | None
    duration_seconds: int | None
    explicit: bool


class AlbumPageBody(CamelModel):
    album_id: str
    title: str
    artists: list[CreditBody]
    year: int | None
    explicit: bool
    artwork: str | None
    tracks: list[AlbumTrackBody]


class ArtistPageBody(CamelModel):
    artist_id: str
    name: str
    description: str | None
    artwork: str | None
    top_tracks: list[TrackBody]
    albums: list[AlbumBody]
    singles: list[AlbumBody]


def use_case_of[U](request: Request, name: str, kind: type[U]) -> U:
    """Sans client OAuth configuré, aucun jeton ne peut être vérifié : 503."""
    use_case = getattr(request.app.state, name)
    if not isinstance(use_case, kind):
        raise ApiProblemError(ProblemCode.OAUTH_NOT_CONFIGURED)
    return use_case


def get_open_album(request: Request) -> OpenAlbum:
    return use_case_of(request, "open_album", OpenAlbum)


def get_open_artist(request: Request) -> OpenArtist:
    return use_case_of(request, "open_artist", OpenArtist)


def found[P](outcome: P | CatalogItemNotFound | TokenRejected) -> P:
    """Élément trouvé, sinon l'erreur du contrat."""
    if isinstance(outcome, TokenRejected):
        raise ApiProblemError(ProblemCode.TOKEN_REJECTED)
    if isinstance(outcome, CatalogItemNotFound):
        raise ApiProblemError(ProblemCode.NOT_FOUND)
    return outcome


@router.get("/albums/{albumId}", response_model_by_alias=True)
def get_album(
    token: Annotated[str, Depends(access_token)],
    album_id: Annotated[str, Path(alias="albumId", pattern=_ALBUM_ID)],
    use_case: Annotated[OpenAlbum, Depends(get_open_album)],
    accept_language: Annotated[str, Header(max_length=256)] = "",
) -> AlbumPageBody:
    """Bloquant (ytmusicapi) : FastAPI l'exécute hors de la boucle d'évènements."""
    return _album(found(use_case(token, album_id, language_of(accept_language))))


@router.get("/artists/{artistId}", response_model_by_alias=True)
def get_artist(
    token: Annotated[str, Depends(access_token)],
    artist_id: Annotated[str, Path(alias="artistId", pattern=ARTIST_ID)],
    use_case: Annotated[OpenArtist, Depends(get_open_artist)],
    accept_language: Annotated[str, Header(max_length=256)] = "",
) -> ArtistPageBody:
    """Bloquant (ytmusicapi) : FastAPI l'exécute hors de la boucle d'évènements."""
    page = found(use_case(token, artist_id, language_of(accept_language)))
    return ArtistPageBody(
        artist_id=page.artist_id,
        name=page.name,
        description=page.description,
        artwork=url_of(page.artwork),
        top_tracks=[track_body(track) for track in page.top_tracks],
        albums=[album_body(album) for album in page.albums],
        singles=[album_body(single) for single in page.singles],
    )


def _album(page: AlbumPage) -> AlbumPageBody:
    return AlbumPageBody(
        album_id=page.album_id,
        title=page.title,
        artists=credits_body(page.artists),
        year=page.year,
        explicit=page.explicit,
        artwork=url_of(page.artwork),
        tracks=[_album_track(track) for track in page.tracks],
    )


def _album_track(track: AlbumTrack) -> AlbumTrackBody:
    return AlbumTrackBody(
        video_id=track.video_id,
        title=track.title,
        artists=credits_body(track.artists),
        track_number=track.track_number,
        duration_seconds=track.duration_seconds,
        explicit=track.explicit,
    )
