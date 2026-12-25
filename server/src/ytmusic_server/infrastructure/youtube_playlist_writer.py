"""Création, modification et suppression d'une playlist (`playlists.insert`, `update` et
`delete`), ajout d'un titre (`playlistItems.insert`) et envoi de son image
(`playlistImages.insert`, ou `update` si elle en a déjà une) par l'API YouTube Data v3
(ADR 0022 à 0024) : 50 unités de quota par écriture. Le jeton n'apparaît jamais dans les
erreurs."""

import json
import secrets
from typing import Final

import httpx2
from pydantic import BaseModel, Field, ValidationError

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import LibraryPlaylist, Visibility
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.domain.playlist_edits import (
    CreationOutcome,
    EditOutcome,
    ImageOutcome,
    ImageRefused,
    ImageSet,
    PlaylistDraft,
    PlaylistEdited,
    PlaylistImage,
    PlaylistRefused,
)
from ytmusic_server.infrastructure.youtube_data_api import (
    API_ROOT,
    HTTP_OK,
    HTTP_UNAUTHORIZED,
    TIMEOUT_SECONDS,
    reason,
    unexpected,
)

_UPLOAD_ROOT: Final = "https://www.googleapis.com/upload/youtube/v3"
_UPLOAD_TIMEOUT_SECONDS: Final = 30.0
_HTTP_NO_CONTENT: Final = 204
_HTTP_BAD_REQUEST: Final = 400
_HTTP_FORBIDDEN: Final = 403
_HTTP_NOT_FOUND: Final = 404
_HTTP_CONFLICT: Final = 409
_REFUSED_PLAYLIST: Final = frozenset(
    {
        "maxPlaylistExceeded",
        "invalidPlaylistSnippet",
        "playlistTitleRequired",
        "playlistForbidden",
        "playlistOperationUnsupported",
        "playlistContainsMaximumNumberOfVideos",
        "playlistItemsNotAccessible",
    }
)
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
        self._http = http

    def create(self, access_token: str, draft: PlaylistDraft) -> CreationOutcome:
        status, payload = self._send(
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
        if status == _HTTP_BAD_REQUEST and reason(payload) in _REFUSED_PLAYLIST:
            return PlaylistRefused()
        raise unexpected("playlists.insert", status, payload)

    def update(self, access_token: str, playlist_id: str, draft: PlaylistDraft) -> EditOutcome:
        status, payload = self._send(
            "PUT",
            f"{API_ROOT}/playlists",
            access_token,
            params={"part": "snippet,status"},
            json_body={"id": playlist_id} | _resource(draft),
        )
        return _edit_outcome("playlists.update", status, payload)

    def delete(self, access_token: str, playlist_id: str) -> EditOutcome:
        status, payload = self._send(
            "DELETE", f"{API_ROOT}/playlists", access_token, params={"id": playlist_id}
        )
        return _edit_outcome("playlists.delete", status, payload)

    def add_track(self, access_token: str, playlist_id: str, video_id: str) -> EditOutcome:
        url = f"{API_ROOT}/playlistItems"
        params = {"part": "id", "playlistId": playlist_id, "videoId": video_id}
        status, payload = self._send("GET", url, access_token, params=params)
        if status != HTTP_OK:
            return _edit_outcome("playlistItems.list", status, payload)
        if _has_items(payload):
            return PlaylistEdited()
        resource = {"kind": "youtube#video", "videoId": video_id}
        snippet = {"playlistId": playlist_id, "resourceId": resource}
        status, payload = self._send(
            "POST", url, access_token, params={"part": "snippet"}, json_body={"snippet": snippet}
        )
        return _edit_outcome("playlistItems.insert", status, payload)

    def set_image(self, access_token: str, playlist_id: str, image: PlaylistImage) -> ImageOutcome:
        snippet = {"playlistId": playlist_id, "type": "hero"}
        status, payload = self._upload("POST", access_token, {"snippet": snippet}, image)
        if status == _HTTP_CONFLICT:
            image_id = self._image_id(access_token, playlist_id)
            metadata = {"id": image_id, "snippet": snippet}
            status, payload = self._upload("PUT", access_token, metadata, image)
        return _image_outcome(status, payload)

    def _image_id(self, access_token: str, playlist_id: str) -> str:
        status, payload = self._send(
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
        return self._send(
            method,
            f"{_UPLOAD_ROOT}/playlistImages",
            access_token,
            params={"part": "snippet", "uploadType": "multipart"},
            content=(body, f"multipart/related; boundary={boundary}"),
        )

    def _send(  # noqa: PLR0913 — une requête et ses options, nommées
        self,
        method: str,
        url: str,
        access_token: str,
        *,
        params: dict[str, str],
        json_body: object = None,
        content: tuple[bytes, str] | None = None,
    ) -> tuple[int, object]:
        headers = {"Authorization": f"Bearer {access_token}"}
        if content is not None:
            headers["Content-Type"] = content[1]
        try:
            response = self._http.request(
                method,
                url,
                params=params,
                headers=headers,
                json=json_body,
                content=None if content is None else content[0],
                timeout=TIMEOUT_SECONDS if content is None else _UPLOAD_TIMEOUT_SECONDS,
            )
        except httpx2.HTTPError as error:
            raise OAuthUnavailableError(f"YouTube unreachable ({type(error).__name__})") from None
        try:
            payload: object = response.json() if response.content else None
        except ValueError:
            payload = None
        return response.status_code, payload


def _resource(draft: PlaylistDraft) -> dict[str, object]:
    """Ressource `playlists` complète : YouTube efface un champ absent d'une modification."""
    return {
        "snippet": {"title": draft.title, "description": draft.description},
        "status": {"privacyStatus": draft.visibility},
    }


def _has_items(payload: object) -> bool:
    try:
        return bool(_ItemList.model_validate(payload).items)
    except ValidationError:
        raise unexpected("playlistItems.list", HTTP_OK, None) from None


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


def _edit_outcome(operation: str, status: int, payload: object) -> EditOutcome:
    if status in {HTTP_OK, _HTTP_NO_CONTENT}:
        return PlaylistEdited()
    if status == HTTP_UNAUTHORIZED:
        return TokenRejected()
    if status == _HTTP_NOT_FOUND:
        return CatalogItemNotFound()
    if status in {_HTTP_BAD_REQUEST, _HTTP_FORBIDDEN} and reason(payload) in _REFUSED_PLAYLIST:
        return PlaylistRefused()
    raise unexpected(operation, status, payload)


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
