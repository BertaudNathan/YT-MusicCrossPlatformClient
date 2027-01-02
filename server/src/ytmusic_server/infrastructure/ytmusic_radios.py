"""Radios de YouTube Music par ytmusicapi (`get_watch_playlist`), sans compte (ADR 0010).

Toute réponse est une entrée externe : un titre mal formé est écarté, une réponse incomprise
vaut une panne."""

import re
from collections.abc import Callable, Mapping
from contextlib import AbstractContextManager
from typing import Annotated, Any, Final, Protocol

from pydantic import BeforeValidator, Field
from ytmusicapi.exceptions import YTMusicServerError

from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.domain.radio import MAX_RADIO_TRACKS, Radio, RadioLookup
from ytmusic_server.infrastructure.ytmusic_catalog import open_ytmusic, unavailable_on_error
from ytmusic_server.infrastructure.ytmusic_models import Thumbnail, TrackItem
from ytmusic_server.infrastructure.ytmusic_pages import each_valid

_RADIO_ID: Final = re.compile(r"RD[A-Za-z0-9_-]{2,64}")
_LENGTH: Final = re.compile(r"(?:(\d{1,2}):)?([0-5]?\d):([0-5]\d)")
# Réponse vide de YouTube Music : titre inconnu, retiré ou sans radio.
_NO_CONTENT: Final = "No content returned by the server"


class RadioClient(Protocol):
    def get_artist(self, channelId: str) -> dict[str, Any]: ...  # noqa: N803 — nom de ytmusicapi

    def get_watch_playlist(
        self,
        *,
        videoId: str | None = None,  # noqa: N803
        playlistId: str | None = None,  # noqa: N803
        limit: int = 25,
        radio: bool = False,
    ) -> Mapping[str, object]: ...


type RadioClientFactory = Callable[[str], AbstractContextManager[RadioClient]]


def seconds_of(length: object) -> int | None:
    """Durée affichée (« 6:10 », « 1:02:03 ») en secondes."""
    match = _LENGTH.fullmatch(length) if isinstance(length, str) else None
    if match is None:
        return None
    hours, minutes, seconds = (int(part or 0) for part in match.groups())
    return hours * 3600 + minutes * 60 + seconds


class _RadioTrack(TrackItem):
    """Les mêmes champs que dans une liste, sous d'autres noms."""

    thumbnails: list[Thumbnail] | None = Field(default=None, validation_alias="thumbnail")
    duration_seconds: Annotated[int | None, BeforeValidator(seconds_of)] = Field(
        default=None, validation_alias="length"
    )


class YTMusicRadios:
    """Implémente `RadioSource`."""

    def __init__(self, open_client: RadioClientFactory = open_ytmusic) -> None:
        self._open = open_client

    def of_track(self, video_id: str, language: str) -> RadioLookup:
        return self._radio(
            language,
            lambda client: client.get_watch_playlist(
                videoId=video_id, radio=True, limit=MAX_RADIO_TRACKS
            ),
        )

    def of_artist(self, artist_id: str, language: str) -> RadioLookup:
        """La page de l'artiste dit quelle radio est la sienne ; certains n'en ont pas."""

        def watch(client: RadioClient) -> object:
            radio_id = client.get_artist(artist_id).get("radioId")
            if not isinstance(radio_id, str) or not _RADIO_ID.fullmatch(radio_id):
                return CatalogItemNotFound()
            return client.get_watch_playlist(playlistId=radio_id, limit=MAX_RADIO_TRACKS)

        return self._radio(language, watch)

    def _radio(self, language: str, watch: Callable[[RadioClient], object]) -> RadioLookup:
        with unavailable_on_error(), self._open(language) as client:
            try:
                raw = watch(client)
            except KeyError:
                return CatalogItemNotFound()
            except YTMusicServerError as error:
                if str(error).startswith(_NO_CONTENT):
                    return CatalogItemNotFound()
                raise
        return raw if isinstance(raw, CatalogItemNotFound) else _parse(raw)


def _parse(raw: object) -> RadioLookup:
    tracks = raw.get("tracks") if isinstance(raw, dict) else None
    if not isinstance(tracks, list):
        raise OAuthUnavailableError("YouTube Music radio not understood")
    return Radio.of(each_valid(tracks, _RadioTrack, _RadioTrack.result)) or CatalogItemNotFound()
