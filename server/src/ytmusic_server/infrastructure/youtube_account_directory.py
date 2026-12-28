"""Identité du compte via l'API YouTube Data v3 (`channels.list`, 1 unité de quota)."""

import httpx2
from pydantic import BaseModel, Field, ValidationError

from ytmusic_server.domain.account import AccountLookup, AccountProfile, NoChannel, TokenRejected
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.youtube_data_api import (
    HTTP_OK,
    HTTP_UNAUTHORIZED,
    get_json,
    unexpected,
)


class _Snippet(BaseModel):
    title: str = Field(min_length=1, max_length=100)


class _Channel(BaseModel):
    # Format promis par le contrat (docs/api/openapi.json, `Account`).
    id: str = Field(pattern=r"^UC[A-Za-z0-9_-]{22}$")
    snippet: _Snippet


class _ChannelList(BaseModel):
    items: list[_Channel] = []


class YouTubeAccountDirectory:
    """Implémente `AccountDirectory` ; le jeton n'apparaît jamais dans les erreurs."""

    def __init__(self, http: httpx2.Client) -> None:
        self._http = http

    def current(self, access_token: str) -> AccountLookup:
        params = {"part": "snippet", "mine": "true"}
        status, payload = get_json(self._http, "channels", params, access_token)
        if status == HTTP_UNAUTHORIZED:
            return TokenRejected()
        if status != HTTP_OK:
            raise unexpected("channels", status, payload)
        try:
            channels = _ChannelList.model_validate(payload).items
        except ValidationError:
            raise OAuthUnavailableError("Unexpected YouTube channels answer") from None
        if not channels:
            return NoChannel()
        return AccountProfile(channel_id=channels[0].id, name=channels[0].snippet.title)
