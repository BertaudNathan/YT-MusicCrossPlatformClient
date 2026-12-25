"""Écritures par l'API YouTube Data v3 (ADR 0022 à 0025), communes aux playlists et à leurs
titres. Le jeton n'apparaît jamais dans les erreurs."""

from typing import Final

import httpx2

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.domain.playlist_edits import EditOutcome, PlaylistEdited, PlaylistRefused
from ytmusic_server.infrastructure.youtube_data_api import (
    HTTP_OK,
    HTTP_UNAUTHORIZED,
    TIMEOUT_SECONDS,
    reason,
    unexpected,
)

_UPLOAD_TIMEOUT_SECONDS: Final = 30.0
_HTTP_NO_CONTENT: Final = 204
_HTTP_BAD_REQUEST: Final = 400
_HTTP_FORBIDDEN: Final = 403
_HTTP_NOT_FOUND: Final = 404
REFUSED_PLAYLIST: Final = frozenset(
    {
        "maxPlaylistExceeded",
        "invalidPlaylistSnippet",
        "playlistTitleRequired",
        "playlistForbidden",
        "playlistOperationUnsupported",
        "playlistContainsMaximumNumberOfVideos",
        "playlistItemsNotAccessible",
        "manualSortRequired",
        "invalidPlaylistItemPosition",
    }
)


class YouTubeWrites:
    """Requêtes au nom du propriétaire d'un jeton."""

    def __init__(self, http: httpx2.Client) -> None:
        self._http = http

    def send(  # noqa: PLR0913 — une requête et ses options, nommées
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


def edit_outcome(operation: str, status: int, payload: object) -> EditOutcome:
    if status in {HTTP_OK, _HTTP_NO_CONTENT}:
        return PlaylistEdited()
    if status == HTTP_UNAUTHORIZED:
        return TokenRejected()
    if status == _HTTP_NOT_FOUND:
        return CatalogItemNotFound()
    if status in {_HTTP_BAD_REQUEST, _HTTP_FORBIDDEN} and reason(payload) in REFUSED_PLAYLIST:
        return PlaylistRefused()
    raise unexpected(operation, status, payload)
