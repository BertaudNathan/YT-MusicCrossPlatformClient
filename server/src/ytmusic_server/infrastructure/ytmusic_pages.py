"""Conversion des pages brutes de `YTMusic.get_album` et `get_artist` (US-LIBRARY-05).

Entrées externes : une page sans titre ou sans nom est illisible (`None`) ; un titre ou un
album mal formé ou indisponible est écarté, le reste de la page est gardé."""

from collections.abc import Callable, Iterable
from typing import Final

from pydantic import BaseModel, ValidationError

from ytmusic_server.domain.catalog import (
    AlbumPage,
    AlbumResult,
    AlbumTrack,
    ArtistPage,
)
from ytmusic_server.infrastructure.ytmusic_models import (
    AlbumItem,
    Credit,
    Illustrated,
    Seconds,
    Text,
    TrackItem,
    VideoId,
    Year,
    credits_of,
)

_MAX_DESCRIPTION: Final = 5000
_MAX_TOP_TRACKS: Final = 10
_MAX_ALBUMS: Final = 50


class _AlbumTrack(BaseModel):
    videoId: VideoId  # noqa: N815 — nom du champ de ytmusicapi
    title: Text
    artists: list[Credit] | None = None
    isAvailable: bool = True  # noqa: N815
    isExplicit: bool = False  # noqa: N815
    trackNumber: int | None = None  # noqa: N815
    duration_seconds: Seconds = None

    def track(self) -> AlbumTrack | None:
        if not self.isAvailable:
            return None
        return AlbumTrack(
            video_id=self.videoId,
            title=self.title,
            artists=credits_of(self.artists),
            track_number=self.trackNumber if self.trackNumber and self.trackNumber > 0 else None,
            duration_seconds=self.duration_seconds,
            explicit=self.isExplicit,
        )


class _Album(Illustrated):
    title: Text
    artists: list[Credit] | None = None
    year: Year = None
    isExplicit: bool = False  # noqa: N815


class _Artist(Illustrated):
    name: Text
    description: str | None = None


def parse_album(raw: object, album_id: str) -> AlbumPage | None:
    """Album lisible, ou `None` si sa page n'a pas la forme attendue."""
    album = _model(_Album, raw)
    if album is None or not isinstance(raw, dict):
        return None
    return AlbumPage(
        album_id=album_id,
        title=album.title,
        artists=credits_of(album.artists),
        year=album.year,
        explicit=album.isExplicit,
        artwork=album.artwork(),
        tracks=tuple(each_valid(raw.get("tracks"), _AlbumTrack, _AlbumTrack.track)),
    )


def parse_artist(raw: object, artist_id: str) -> ArtistPage | None:
    """Artiste lisible, ou `None` si sa page n'a pas la forme attendue."""
    artist = _model(_Artist, raw)
    if artist is None or not isinstance(raw, dict):
        return None
    description = (artist.description or "").strip()[:_MAX_DESCRIPTION]
    return ArtistPage(
        artist_id=artist_id,
        name=artist.name,
        description=description or None,
        artwork=artist.artwork(),
        top_tracks=_section(raw, "songs", TrackItem, TrackItem.result)[:_MAX_TOP_TRACKS],
        albums=_albums(raw, "albums"),
        singles=_albums(raw, "singles"),
    )


def _albums(raw: dict[str, object], key: str) -> tuple[AlbumResult, ...]:
    return _section(raw, key, AlbumItem, AlbumItem.result)[:_MAX_ALBUMS]


def _section[M: BaseModel, T](
    raw: dict[str, object], key: str, model: type[M], convert: Callable[[M], T | None]
) -> tuple[T, ...]:
    section = raw.get(key)
    items = section.get("results") if isinstance(section, dict) else None
    return tuple(each_valid(items, model, convert))


def each_valid[M: BaseModel, T](
    items: object, model: type[M], convert: Callable[[M], T | None]
) -> Iterable[T]:
    """Éléments valides de la liste `items`, convertis ; les autres sont écartés."""
    for item in items if isinstance(items, list) else ():
        parsed = _model(model, item)
        converted = None if parsed is None else convert(parsed)
        if converted is not None:
            yield converted


def _model[M: BaseModel](model: type[M], raw: object) -> M | None:
    try:
        return model.model_validate(raw)
    except ValidationError:
        return None
