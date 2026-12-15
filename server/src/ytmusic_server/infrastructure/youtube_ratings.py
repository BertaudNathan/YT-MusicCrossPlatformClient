"""Aimer un titre, ou ne plus l'aimer, par l'API YouTube Data v3 (ADR 0018) : `videos.rate`,
50 unités de quota. Idempotent : la note demandée remplace la précédente."""

from typing import Final

import httpx2

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import Rated, RatingOutcome
from ytmusic_server.infrastructure.youtube_data_api import HTTP_UNAUTHORIZED, post, unexpected

_HTTP_NO_CONTENT: Final = 204
_HTTP_NOT_FOUND: Final = 404


class YouTubeRatings:
    """Implémente `AccountRatings`."""

    def __init__(self, http: httpx2.Client) -> None:
        self._http = http

    def rate(self, access_token: str, video_id: str, *, liked: bool) -> RatingOutcome:
        params = {"id": video_id, "rating": "like" if liked else "none"}
        status, payload = post(self._http, "videos/rate", params, access_token)
        if status == _HTTP_NO_CONTENT:
            return Rated()
        if status == HTTP_UNAUTHORIZED:
            return TokenRejected()
        if status == _HTTP_NOT_FOUND:
            return CatalogItemNotFound()
        raise unexpected("videos.rate", status, payload)
