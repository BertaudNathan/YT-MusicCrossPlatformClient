"""Création, modification et suppression d'une playlist (`playlists.insert`, `update` et
`delete`) et envoi de son image (`playlistImages.insert`, ou `update` si elle en a déjà une) par
l'API YouTube Data v3 (ADR 0022 et 0023) : 50 unités de quota par écriture."""

import json
import secrets
from typing import Final

import httpx2
from pydantic import BaseModel, Field, ValidationError

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import LibraryPlaylist, Visibility
from ytmusic_server.domain.playlist_edits import (
    CreationOutcome,
    EditOutcome,
    ImageOutcome,
    ImageRefused,
    ImageSet,
    PlaylistDraft,
    PlaylistImage,
    PlaylistRefused,
)
from ytmusic_server.infrastructure.youtube_data_api import (
    API_ROOT,
    HTTP_OK,
    HTTP_UNAUTHORIZED,
    reason,
    unexpected,
)
from ytmusic_server.infrastructure.youtube_writes import (
    REFUSED_PLAYLIST,
    YouTubeWrites,
    edit_outcome,
)

_UPLOAD_ROOT: Final = "https://www.googleapis.com/upload/youtube/v3"
_HTTP_BAD_REQUEST: Final = 400
_HTTP_FORBIDDEN: Final = 403
_HTTP_NOT_FOUND: Final = 404
_HTTP_CONFLICT: Final = 409
_PLAYLIST_ID: Final = r"^[A-Za-z0-9_-]{2,64}$"


class _Snippet(BaseModel):
    title: str = Field(min_length=1, max_length=500)


class _Status(BaseModel):
    privacy_status: Visibility = Field(alias="privacyStatus")


class _Inserted(BaseModel):
    id: str = Field(pattern=_PLAYLIST_ID)
    snippet: _Snippet
    status: _Status


class _Item(BaseModel):
    id: str = Field(min_length=1, max_length=200)


class _ItemList(BaseModel):
    items: list[_Item]


class YouTubePlaylistWriter:
    """Implémente `PlaylistWriter`."""

    def __init__(self, http: httpx2.Client) -> None:
        self._writes = YouTubeWrites(http)

    def create(self, access_token: str, draft: PlaylistDraft) -> CreationOutcome:
        status, payload = self._writes.send(
            "POST",
            f"{API_ROOT}/playlists",
            access_token,
            params={"part": "snippet,status"},
            json_body=_resource(draft),
        )
        if status == HTTP_OK:
            return _created(payload)
        if status == HTTP_UNAUTHORIZED:
            return TokenRejected()
        if status == _HTTP_BAD_REQUEST and reason(payload) in REFUSED_PLAYLIST:
            return PlaylistRefused()
        raise unexpected("playlists.insert", status, payload)

    def update(self, access_token: str, playlist_id: str, draft: PlaylistDraft) -> EditOutcome:
        status, payload = self._writes.send(
            "PUT",
            f"{API_ROOT}/playlists",
            access_token,
            params={"part": "snippet,status"},
            json_body={"id": playlist_id} | _resource(draft),
        )
        return edit_outcome("playlists.update", status, payload)

    def delete(self, access_token: str, playlist_id: str) -> EditOutcome:
        status, payload = self._writes.send(
            "DELETE", f"{API_ROOT}/playlists", access_token, params={"id": playlist_id}
        )
        return edit_outcome("playlists.delete", status, payload)

    def set_image(self, access_token: str, playlist_id: str, image: PlaylistImage) -> ImageOutcome:
        snippet = {"playlistId": playlist_id, "type": "hero"}
        status, payload = self._upload("POST", access_token, {"snippet": snippet}, image)
        if status == _HTTP_CONFLICT:
            image_id = self._image_id(access_token, playlist_id)
            metadata = {"id": image_id, "snippet": snippet}
            status, payload = self._upload("PUT", access_token, metadata, image)
        return _image_outcome(status, payload)

    def _image_id(self, access_token: str, playlist_id: str) -> str:
        status, payload = self._writes.send(
            "GET",
            f"{API_ROOT}/playlistImages",
            access_token,
            params={"part": "id", "playlistId": playlist_id},
        )
        try:
            items = _ItemList.model_validate(payload).items
        except ValidationError:
            items = []
        if status != HTTP_OK or not items:
            raise unexpected("playlistImages.list", status, payload)
        return items[0].id

    def _upload(
        self, method: str, access_token: str, metadata: object, image: PlaylistImage
    ) -> tuple[int, object]:
        boundary = secrets.token_hex(16)
        body = b"".join(
            [
                f"--{boundary}\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n".encode(),
                json.dumps(metadata).encode(),
                f"\r\n--{boundary}\r\nContent-Type: {image.media_type}\r\n\r\n".encode(),
                image.content,
                f"\r\n--{boundary}--".encode(),
            ]
        )
        return self._writes.send(
            method,
            f"{_UPLOAD_ROOT}/playlistImages",
            access_token,
            params={"part": "snippet", "uploadType": "multipart"},
            content=(body, f"multipart/related; boundary={boundary}"),
        )


def _resource(draft: PlaylistDraft) -> dict[str, object]:
    """Ressource `playlists` complète : YouTube efface un champ absent d'une modification."""
    return {
        "snippet": {"title": draft.title, "description": draft.description},
        "status": {"privacyStatus": draft.visibility},
    }


def _created(payload: object) -> LibraryPlaylist:
    try:
        inserted = _Inserted.model_validate(payload)
    except ValidationError:
        raise unexpected("playlists.insert", HTTP_OK, None) from None
    return LibraryPlaylist(
        playlist_id=inserted.id,
        title=inserted.snippet.title,
        track_count=0,
        visibility=inserted.status.privacy_status,
    )


def _image_outcome(status: int, payload: object) -> ImageOutcome:
    if status == HTTP_OK:
        return ImageSet()
    if status == HTTP_UNAUTHORIZED:
        return TokenRejected()
    if status == _HTTP_NOT_FOUND:
        return CatalogItemNotFound()
    if status == _HTTP_BAD_REQUEST or (
        status == _HTTP_FORBIDDEN and reason(payload) == "forbidden"
    ):
        return ImageRefused()
    raise unexpected("playlistImages", status, payload)
