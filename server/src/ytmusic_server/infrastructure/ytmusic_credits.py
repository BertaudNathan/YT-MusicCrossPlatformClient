"""Album et artistes d'un titre par ytmusicapi (`get_watch_playlist`), sans compte (ADR 0027).

La file de lecture d'un titre commence par lui, avec ses artistes et son album : une requête
par titre. Toute réponse est une entrée externe : un identifiant mal formé est oublié, une
réponse incomprise ne donne aucun crédit."""

from collections.abc import Callable, Mapping
from contextlib import AbstractContextManager
from typing import Final, Protocol

from pydantic import BaseModel, ValidationError

from ytmusic_server.domain.track_credits import TrackCredits
from ytmusic_server.infrastructure.ytmusic_catalog import open_ytmusic, unavailable_on_error
from ytmusic_server.infrastructure.ytmusic_models import AlbumRef, Credit, VideoId, credits_of

# Les noms d'artistes et d'albums ne se traduisent pas : une langue pour tous les comptes.
_LANGUAGE: Final = "en"


class WatchClient(Protocol):
    def get_watch_playlist(self, *, videoId: str, limit: int) -> Mapping[str, object]: ...  # noqa: N803


type WatchClientFactory = Callable[[str], AbstractContextManager[WatchClient]]


class _Track(BaseModel):
    videoId: VideoId  # noqa: N815 — nom du champ de ytmusicapi
    artists: list[Credit] | None = None
    album: AlbumRef | None = None

    def credits(self) -> TrackCredits:
        return TrackCredits(
            artists=credits_of(self.artists),
            album_title=None if self.album is None else self.album.name,
            album_id=None if self.album is None else self.album.album_id(),
        )


class YTMusicCredits:
    """Implémente `TrackCreditsSource`."""

    def __init__(self, open_client: WatchClientFactory = open_ytmusic) -> None:
        self._open = open_client

    def credits(self, video_id: str) -> TrackCredits:
        with unavailable_on_error(), self._open(_LANGUAGE) as client:
            raw = client.get_watch_playlist(videoId=video_id, limit=1)
        return _first(raw, video_id)


def _first(raw: object, video_id: str) -> TrackCredits:
    tracks = raw.get("tracks") if isinstance(raw, dict) else None
    if not isinstance(tracks, list) or not tracks:
        return TrackCredits()
    try:
        track = _Track.model_validate(tracks[0])
    except ValidationError:
        return TrackCredits()
    return track.credits() if track.videoId == video_id else TrackCredits()
