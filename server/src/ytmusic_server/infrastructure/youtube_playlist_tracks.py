"""Titres d'une playlist, en écriture : ajout, retrait et déplacement (`playlistItems.insert`,
`delete` et `update`) par l'API YouTube Data v3 (ADR 0024 et 0025), 50 unités de quota chacun.
Chacun lit d'abord les lignes des titres concernés (`playlistItems.list`, une unité par titre) :
le rejouer ne change rien."""

from typing import Final

import httpx2
from pydantic import Field, ValidationError

from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.playlist_edits import EditOutcome, PlaylistEdited, PlaylistRow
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


class YouTubePlaylistTracks:
    """Implémente `PlaylistTracks`."""

    def __init__(self, http: httpx2.Client) -> None:
        self._writes = YouTubeWrites(http)

    def add(self, access_token: str, playlist_id: str, video_id: str) -> EditOutcome:
        copies = self._copies(access_token, playlist_id, video_id)
        if not isinstance(copies, list):
            return copies
        if copies:
            return PlaylistEdited()
        body = {"snippet": _snippet(playlist_id, video_id)}
        return self._write("insert", "POST", access_token, body)

    def remove(
        self, access_token: str, playlist_id: str, row: PlaylistRow, *, keep: int
    ) -> EditOutcome:
        copies = self._copies(access_token, playlist_id, row.video_id)
        if not isinstance(copies, list):
            return copies
        known = [copy for copy in copies if copy.id == row.item_id]
        for copy in copies[keep:] if row.item_id is None else known:
            status, payload = self._writes.send(
                "DELETE", _URL, access_token, params={"id": copy.id}
            )
            outcome = edit_outcome("playlistItems.delete", status, payload)
            # Retirée entre-temps : il n'y a plus rien à retirer.
            if not isinstance(outcome, PlaylistEdited | CatalogItemNotFound):
                return outcome
        return PlaylistEdited()

    def move(
        self, access_token: str, playlist_id: str, row: PlaylistRow, *, after: PlaylistRow | None
    ) -> EditOutcome:
        moved = self._item(access_token, playlist_id, row)
        if not isinstance(moved, _Item):
            return moved
        target = 0
        if after is not None:
            previous = self._item(access_token, playlist_id, after)
            if not isinstance(previous, _Item):
                return previous
            if previous.id == moved.id:
                return CatalogItemNotFound()
            target = _place_after(previous, moved)
        if target == moved.snippet.position:
            return PlaylistEdited()
        snippet = _snippet(playlist_id, row.video_id) | {"position": target}
        return self._write("update", "PUT", access_token, {"id": moved.id, "snippet": snippet})

    def _write(self, operation: str, method: str, access_token: str, body: object) -> EditOutcome:
        status, payload = self._writes.send(
            method, _URL, access_token, params={"part": "snippet"}, json_body=body
        )
        return edit_outcome(f"playlistItems.{operation}", status, payload)

    def _item(self, access_token: str, playlist_id: str, row: PlaylistRow) -> _Item | EditOutcome:
        copies = self._copies(access_token, playlist_id, row.video_id)
        if not isinstance(copies, list):
            return copies
        found = (copy for copy in copies if row.item_id in (None, copy.id))
        return next(found, CatalogItemNotFound())

    def _copies(
        self, access_token: str, playlist_id: str, video_id: str
    ) -> list[_Item] | EditOutcome:
        """Lignes du titre, dans l'ordre de la playlist : une seule page, sans lire le reste de
        la playlist ; ou pourquoi elles ne peuvent pas être lues."""
        params = {
            "part": "snippet",
            "playlistId": playlist_id,
            "videoId": video_id,
            "maxResults": str(PAGE_SIZE),
        }
        status, payload = self._writes.send("GET", _URL, access_token, params=params)
        if status != HTTP_OK:
            return edit_outcome("playlistItems.list", status, payload)
        return sorted(_page_of(payload).items, key=lambda item: item.snippet.position)


def _place_after(previous: _Item, moved: _Item) -> int:
    """Place juste après `previous`, une fois `moved` ôtée de la sienne."""
    place = previous.snippet.position
    return place if place > moved.snippet.position else place + 1


def _page_of(payload: object) -> _Page:
    try:
        return _Page.model_validate(payload)
    except ValidationError:
        raise unexpected("playlistItems.list", HTTP_OK, None) from None


def _snippet(playlist_id: str, video_id: str) -> dict[str, object]:
    resource = {"kind": "youtube#video", "videoId": video_id}
    return {"playlistId": playlist_id, "resourceId": resource}
