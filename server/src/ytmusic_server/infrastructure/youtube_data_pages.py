"""Lecture paginée de l'API YouTube Data v3 (ADR 0018) : modèles communs et pages de 50
éléments, partagés par la bibliothèque et les playlists."""

from collections.abc import Iterator
from typing import Final

import httpx2
from pydantic import BaseModel, ConfigDict, Field, ValidationError
from pydantic.alias_generators import to_camel

from ytmusic_server.domain.catalog import Artwork
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.youtube_data_api import (
    HTTP_OK,
    HTTP_UNAUTHORIZED,
    get_json,
    unexpected,
)

PAGE_SIZE: Final = 50
_HTTP_NOT_FOUND: Final = 404


class DataModel(BaseModel):
    """Ressource de l'API, en camelCase."""

    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)


class _Thumbnail(DataModel):
    url: str


class Thumbnails(DataModel):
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


class Snippet(DataModel):
    title: str = Field(min_length=1, max_length=500)
    thumbnails: Thumbnails = Thumbnails()


class _Page(DataModel):
    items: list[object] = []
    next_page_token: str | None = None


class RejectedError(Exception):
    """Google refuse le jeton : interrompt la lecture des pages."""


class MissingError(OAuthUnavailableError):
    """Ressource introuvable (404) : une panne pour qui ne l'attend pas."""


class PageReader:
    """Pages d'une ressource, jusqu'à la dernière ou à `max_pages`."""

    def __init__(self, http: httpx2.Client) -> None:
        self._http = http

    def pages(
        self, resource: str, params: dict[str, str], token: str, max_pages: int
    ) -> Iterator[list[object]]:
        page_token: str | None = None
        for _ in range(max_pages):
            page = self._page(resource, _with_page(params, page_token), token)
            yield page.items
            page_token = page.next_page_token
            if page_token is None:
                return

    def valid_items[M: DataModel](
        self, resource: str, params: dict[str, str], token: str, model: type[M], max_pages: int
    ) -> list[M]:
        """Éléments de toutes les pages ; un élément mal formé est écarté, pas le reste."""
        pages = self.pages(resource, params, token, max_pages)
        return [item for page in pages for item in valid_list(model, page)]

    def _page(self, resource: str, params: dict[str, str], token: str) -> _Page:
        status, payload = get_json(self._http, resource, params, token)
        if status == HTTP_UNAUTHORIZED:
            raise RejectedError
        if status == _HTTP_NOT_FOUND:
            raise MissingError(f"YouTube {resource} not found")
        if status != HTTP_OK:
            raise unexpected(resource, status, payload)
        try:
            return _Page.model_validate(payload)
        except ValidationError:
            raise unexpected(resource, status, None) from None


def valid_list[M: DataModel](model: type[M], raw: list[object]) -> list[M]:
    """Éléments de `raw` conformes à `model`, dans l'ordre."""
    valid = (_valid(model, item) for item in raw)
    return [item for item in valid if item is not None]


def _with_page(params: dict[str, str], page_token: str | None) -> dict[str, str]:
    paged = {**params, "maxResults": str(PAGE_SIZE)}
    return paged if page_token is None else {**paged, "pageToken": page_token}


def _valid[M: DataModel](model: type[M], raw: object) -> M | None:
    try:
        return model.model_validate(raw)
    except ValidationError:
        return None
