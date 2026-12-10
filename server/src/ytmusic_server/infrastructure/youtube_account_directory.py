"""Identité du compte via l'API YouTube Data v3 (`channels.list`, 1 unité de quota)."""

from typing import Final

import httpx2
from pydantic import BaseModel, Field, ValidationError

from ytmusic_server.domain.account import AccountLookup, AccountProfile, NoChannel, TokenRejected
from ytmusic_server.domain.oauth import OAuthUnavailableError

CHANNELS_URL: Final = "https://www.googleapis.com/youtube/v3/channels"
_TIMEOUT_SECONDS: Final = 10.0
_HTTP_OK: Final = 200
_HTTP_UNAUTHORIZED: Final = 401


class _Snippet(BaseModel):
    title: str = Field(min_length=1, max_length=100)


class _Channel(BaseModel):
    # Format promis par le contrat (docs/api/openapi.json, `Account`).
    id: str = Field(pattern=r"^UC[A-Za-z0-9_-]{22}$")
    snippet: _Snippet


class _ChannelList(BaseModel):
    items: list[_Channel] = []


class _ErrorItem(BaseModel):
    reason: str


class _ErrorDetail(BaseModel):
    errors: list[_ErrorItem] = []


class _ErrorBody(BaseModel):
    error: _ErrorDetail


class YouTubeAccountDirectory:
    """Implémente `AccountDirectory` ; le jeton n'apparaît jamais dans les erreurs."""

    def __init__(self, http: httpx2.Client) -> None:
        self._http = http

    def current(self, access_token: str) -> AccountLookup:
        status, payload = self._get(access_token)
        if status == _HTTP_UNAUTHORIZED:
            return TokenRejected()
        if status != _HTTP_OK:
            raise OAuthUnavailableError(
                f"YouTube channels request failed (HTTP {status}, {_reason(payload)})"
            )
        try:
            channels = _ChannelList.model_validate(payload).items
        except ValidationError:
            raise OAuthUnavailableError("Unexpected YouTube channels answer") from None
        if not channels:
            return NoChannel()
        return AccountProfile(channel_id=channels[0].id, name=channels[0].snippet.title)

    def _get(self, access_token: str) -> tuple[int, object]:
        try:
            response = self._http.get(
                CHANNELS_URL,
                params={"part": "snippet", "mine": "true"},
                headers={"Authorization": f"Bearer {access_token}"},
                timeout=_TIMEOUT_SECONDS,
            )
            payload: object = response.json()
        except httpx2.HTTPError as error:
            raise OAuthUnavailableError(f"YouTube unreachable ({type(error).__name__})") from None
        except ValueError:
            raise OAuthUnavailableError("YouTube answered with invalid JSON") from None
        return response.status_code, payload


def _reason(payload: object) -> str | None:
    try:
        errors = _ErrorBody.model_validate(payload).error.errors
    except ValidationError:
        return None
    return errors[0].reason if errors else None
