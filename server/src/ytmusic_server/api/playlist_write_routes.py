"""Routes `POST /v1/library/playlists` (créer une playlist, US-PLAYLIST-01) et
`PUT /v1/playlists/{playlistId}/image` (son image, US-PLAYLIST-01 et 04), ADR 0022."""

import re
from typing import Annotated, Final

from fastapi import APIRouter, Depends, Header, Path, Request, Response
from pydantic import Field, field_validator

from ytmusic_server.api.bearer import access_token
from ytmusic_server.api.catalog_bodies import CamelModel
from ytmusic_server.api.library_routes import LibraryPlaylistBody, playlist_body
from ytmusic_server.api.problems import ApiProblemError, ProblemCode
from ytmusic_server.application.create_playlist import CreatePlaylist
from ytmusic_server.application.set_playlist_image import SetPlaylistImage
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import LibraryPlaylist, Visibility
from ytmusic_server.domain.playlist_edits import (
    MAX_IMAGE_BYTES,
    ImageRefused,
    PlaylistDraft,
    PlaylistImage,
    PlaylistRefused,
)

router = APIRouter(prefix="/v1", tags=["library"])
_PLAYLIST_ID: Final = r"^[A-Za-z0-9_-]{2,64}$"
_IDEMPOTENCY_KEY: Final = r"^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$"
# Une balise : « < » collé à une lettre ou à « / », jusqu'au « > » ; YouTube les refuse.
_HTML_TAG: Final = re.compile(r"</?[A-Za-z][^<>]*>")


class PlaylistDraftBody(CamelModel):
    # Comme le contrat (`additionalProperties: false`) : un champ inconnu est refusé.
    model_config = CamelModel.model_config | {"extra": "forbid"}

    title: str = Field(min_length=1, max_length=150)
    description: str = Field(max_length=5000)
    visibility: Visibility

    @field_validator("title", "description")
    @classmethod
    def _without_tags(cls, text: str) -> str:
        if _HTML_TAG.search(text):
            msg = "HTML tags are not allowed"
            raise ValueError(msg)
        return text


def get_create_playlist(request: Request) -> CreatePlaylist:
    use_case: CreatePlaylist = request.app.state.create_playlist
    return use_case


def get_set_playlist_image(request: Request) -> SetPlaylistImage:
    use_case: SetPlaylistImage = request.app.state.set_playlist_image
    return use_case


@router.post("/library/playlists", status_code=201, response_model_by_alias=True)
def create_playlist(
    token: Annotated[str, Depends(access_token)],
    key: Annotated[str, Header(alias="Idempotency-Key", pattern=_IDEMPOTENCY_KEY)],
    body: PlaylistDraftBody,
    use_case: Annotated[CreatePlaylist, Depends(get_create_playlist)],
) -> LibraryPlaylistBody:
    """Bloquant (httpx2) : FastAPI l'exécute hors de la boucle d'évènements."""
    draft = PlaylistDraft(
        title=body.title, description=body.description, visibility=body.visibility
    )
    outcome = use_case(token, key, draft)
    if isinstance(outcome, TokenRejected):
        raise ApiProblemError(ProblemCode.TOKEN_REJECTED)
    if isinstance(outcome, PlaylistRefused):
        raise ApiProblemError(ProblemCode.PLAYLIST_REFUSED)
    if not isinstance(outcome, LibraryPlaylist):  # pragma: no cover — issues épuisées
        raise ApiProblemError(ProblemCode.INTERNAL_ERROR)
    return playlist_body(outcome)


async def image_body(request: Request) -> PlaylistImage:
    """Image reçue, lue sans dépasser la limite : au-delà, elle est refusée sans être gardée."""
    content = bytearray()
    async for chunk in request.stream():
        content += chunk
        if len(content) > MAX_IMAGE_BYTES:
            raise ApiProblemError(ProblemCode.IMAGE_REFUSED)
    media_type = request.headers.get("content-type", "").split(";")[0].strip().lower()
    image = PlaylistImage.of(bytes(content), media_type)
    if isinstance(image, ImageRefused):
        raise ApiProblemError(ProblemCode.IMAGE_REFUSED)
    return image


@router.put("/playlists/{playlistId}/image", status_code=204)
def set_playlist_image(
    token: Annotated[str, Depends(access_token)],
    playlist_id: Annotated[str, Path(alias="playlistId", pattern=_PLAYLIST_ID)],
    image: Annotated[PlaylistImage, Depends(image_body)],
    use_case: Annotated[SetPlaylistImage, Depends(get_set_playlist_image)],
) -> Response:
    """Bloquant (httpx2) : FastAPI l'exécute hors de la boucle d'évènements."""
    outcome = use_case(token, playlist_id, image)
    if isinstance(outcome, TokenRejected):
        raise ApiProblemError(ProblemCode.TOKEN_REJECTED)
    if isinstance(outcome, CatalogItemNotFound):
        raise ApiProblemError(ProblemCode.NOT_FOUND)
    if isinstance(outcome, ImageRefused):
        raise ApiProblemError(ProblemCode.IMAGE_REFUSED)
    return Response(status_code=204)
