"""Titres d'une playlist, en écriture : ajout, retrait et déplacement (`playlistItems.insert`,
`delete` et `update`) par l'API YouTube Data v3 (ADR 0024 et 0025), 50 unités de quota chacun.
Chacun lit d'abord la playlist (`playlistItems.list`, une unité par page) : le rejouer ne change
rien."""

from typing import Final

import httpx2
from pydantic import Field, ValidationError

from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import MAX_PLAYLIST_TRACKS
from ytmusic_server.domain.playlist_edits import EditOutcome, PlaylistEdited
from ytmusic_server.infrastructure.youtube_data_api import API_ROOT, HTTP_OK, unexpected
from ytmusic_server.infrastructure.youtube_data_pages import PAGE_SIZE, DataModel
from ytmusic_server.infrastructure.youtube_writes import YouTubeWrites, edit_outcome

_URL: Final = f"{API_ROOT}/playlistItems"


class _Resource(DataModel):
    video_id: str


class _Snippet(DataModel):
    position: int = Field(ge=0)
    resource_id: _Resource


class _Item(DataModel):
    id: str = Field(min_length=1, max_length=200)
    snippet: _Snippet


class _Page(DataModel):
    items: list[_Item]
    next_page_token: str | None = None


class YouTubePlaylistTracks:
    """Implémente `PlaylistTracks`."""

    def __init__(self, http: httpx2.Client) -> None:
        self._writes = YouTubeWrites(http)

    def add(self, access_token: str, playlist_id: str, video_id: str) -> EditOutcome:
        copies = self._items(access_token, playlist_id, {"videoId": video_id})
        if not isinstance(copies, list):
            return copies
        if copies:
            return PlaylistEdited()
        body = {"snippet": _snippet(playlist_id, video_id)}
        return self._write("insert", "POST", access_token, body)

    def remove(
        self, access_token: str, playlist_id: str, video_id: str, *, keep: int
    ) -> EditOutcome:
        copies = self._items(access_token, playlist_id, {"videoId": video_id})
        if not isinstance(copies, list):
            return copies
        for copy in copies[keep:]:
            status, payload = self._writes.send(
                "DELETE", _URL, access_token, params={"id": copy.id}
            )
            outcome = edit_outcome("playlistItems.delete", status, payload)
            # Retirée entre-temps : il n'y a plus rien à retirer.
            if not isinstance(outcome, PlaylistEdited | CatalogItemNotFound):
                return outcome
        return PlaylistEdited()

    def move(
        self, access_token: str, playlist_id: str, video_id: str, *, after: str | None
    ) -> EditOutcome:
        items = self._items(access_token, playlist_id, {})
        if not isinstance(items, list):
            return items
        videos = [item.snippet.resource_id.video_id for item in items]
        if video_id not in videos:
            return CatalogItemNotFound()
        source = videos.index(video_id)
        others = videos[:source] + videos[source + 1 :]
        if after is not None and after not in others:
            return CatalogItemNotFound()
        target = 0 if after is None else others.index(after) + 1
        if target == source:
            return PlaylistEdited()
        snippet = _snippet(playlist_id, video_id) | {"position": target}
        body = {"id": items[source].id, "snippet": snippet}
        return self._write("update", "PUT", access_token, body)

    def _write(self, operation: str, method: str, access_token: str, body: object) -> EditOutcome:
        status, payload = self._writes.send(
            method, _URL, access_token, params={"part": "snippet"}, json_body=body
        )
        return edit_outcome(f"playlistItems.{operation}", status, payload)

    def _items(
        self, access_token: str, playlist_id: str, only: dict[str, str]
    ) -> list[_Item] | EditOutcome:
        """Titres de la playlist, vidéos illisibles comprises, dans son ordre ; ou pourquoi ils
        ne peuvent pas être lus."""
        params = {"part": "snippet", "playlistId": playlist_id, "maxResults": str(PAGE_SIZE)} | only
        items: list[_Item] = []
        for _ in range(MAX_PLAYLIST_TRACKS // PAGE_SIZE):
            status, payload = self._writes.send("GET", _URL, access_token, params=params)
            if status != HTTP_OK:
                return edit_outcome("playlistItems.list", status, payload)
            page = _page_of(payload)
            items += page.items
            if page.next_page_token is None:
                break
            params |= {"pageToken": page.next_page_token}
        return sorted(items, key=lambda item: item.snippet.position)


def _page_of(payload: object) -> _Page:
    try:
        return _Page.model_validate(payload)
    except ValidationError:
        raise unexpected("playlistItems.list", HTTP_OK, None) from None


def _snippet(playlist_id: str, video_id: str) -> dict[str, object]:
    resource = {"kind": "youtube#video", "videoId": video_id}
    return {"playlistId": playlist_id, "resourceId": resource}
