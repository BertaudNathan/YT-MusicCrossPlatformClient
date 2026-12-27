"""Faux Google pour les lectures de l'API YouTube Data."""

from typing import Any

import httpx2

from ytmusic_server.infrastructure.youtube_library import YouTubeLibrary

type Pages = dict[str, list[dict[str, Any]]]


class FakeGoogle:
    """Faux Google : sert les pages de chaque ressource, dans l'ordre, et note les requêtes."""

    def __init__(
        self, pages: Pages, status: int = 200, missing: frozenset[str] = frozenset()
    ) -> None:
        self._pages = pages
        self._status = status
        self._missing = missing
        self.sent: list[httpx2.Request] = []

    def handle(self, request: httpx2.Request) -> httpx2.Response:
        self.sent.append(request)
        resource = request.url.path.rsplit("/", 1)[-1]
        if resource in self._missing:
            return httpx2.Response(
                404, json={"error": {"errors": [{"reason": "playlistNotFound"}]}}
            )
        token = request.url.params.get("pageToken")
        index = int(token) if token else 0
        page = self._pages.get(resource, [{}])[index]
        return httpx2.Response(self._status, json=page)

    def asked(self, resource: str, **params: str) -> list[httpx2.Request]:
        """Requêtes faites à `resource` avec ces paramètres."""
        return [
            request
            for request in self.sent
            if request.url.path.endswith(f"/{resource}")
            and all(request.url.params.get(key) == value for key, value in params.items())
        ]

    def library(self) -> YouTubeLibrary:
        return YouTubeLibrary(httpx2.Client(transport=httpx2.MockTransport(self.handle)))
