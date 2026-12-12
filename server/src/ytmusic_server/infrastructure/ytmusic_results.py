"""Conversion des résultats bruts de `YTMusic.search` en résultats du domaine.

Toute réponse de YouTube Music est une entrée externe : un résultat dont un champ manque
ou n'a pas le format attendu est écarté, jamais transmis à l'app."""

import re
from collections.abc import Callable, Iterable, Mapping
from typing import Annotated, Any, Final, Literal

from pydantic import BaseModel, BeforeValidator, Field, ValidationError

from ytmusic_server.domain.catalog import (
    AlbumResult,
    ArtistCredit,
    ArtistResult,
    Artwork,
    PlaylistResult,
    SearchResult,
    TrackResult,
)

_PLAYLIST_PREFIX: Final = "VL"
_CHANNEL_ID: Final = r"^UC[A-Za-z0-9_-]{22}$"
# Taille demandée à Google : nette pour la pochette du lecteur plein écran sur un
# téléphone dense ; YouTube Music n'en donne souvent que de 60 à 120 pixels.
_ARTWORK_SIDE: Final = 1080
# Les images de googleusercontent.com et ggpht.com portent leur taille en fin
# d'adresse : « =w60-h60-… » ou « =s88-… ».
_GOOGLE_SIZE: Final = re.compile(r"=(?:w\d+-h\d+|s\d+)(?=-|$)")


def _or_none(pattern: str) -> Callable[[object], object]:
    """Un identifiant d'artiste mal formé n'invalide pas le résultat : il est oublié."""
    compiled = re.compile(pattern)
    return lambda value: value if isinstance(value, str) and compiled.fullmatch(value) else None


def _year(value: object) -> object:
    return int(value) if isinstance(value, str) and value.isdigit() else None


type _Text = Annotated[str, Field(min_length=1, max_length=500)]
type _VideoId = Annotated[str, Field(pattern=r"^[A-Za-z0-9_-]{11}$")]


class _Thumbnail(BaseModel):
    url: str
    width: int = 0


class _Credit(BaseModel):
    name: _Text
    id: Annotated[str | None, BeforeValidator(_or_none(_CHANNEL_ID))] = None

    def credit(self) -> ArtistCredit:
        return ArtistCredit(name=self.name, artist_id=self.id)


class _Named(BaseModel):
    name: _Text


class _Raw(BaseModel):
    thumbnails: list[_Thumbnail] = []

    def artwork(self) -> Artwork | None:
        best = max(self.thumbnails, key=lambda thumbnail: thumbnail.width, default=None)
        return None if best is None else Artwork.of(_sharp(best.url))


def _sharp(url: str) -> str:
    """La même image, demandée en grand ; une image vidéo (ytimg.com) reste telle quelle."""
    side = _ARTWORK_SIDE
    return _GOOGLE_SIZE.sub(
        lambda size: f"=w{side}-h{side}" if size[0].startswith("=w") else f"=s{side}", url, count=1
    )


class _Track(_Raw):
    resultType: Literal["song", "video"]  # noqa: N815 — nom du champ de ytmusicapi
    videoId: _VideoId  # noqa: N815
    title: _Text
    artists: list[_Credit] = []
    album: _Named | None = None
    duration_seconds: Annotated[int, Field(ge=0)] | None = None
    isExplicit: bool = False  # noqa: N815

    def result(self) -> TrackResult:
        return TrackResult(
            video_id=self.videoId,
            title=self.title,
            type=self.resultType,
            artists=tuple(artist.credit() for artist in self.artists),
            album_title=None if self.album is None else self.album.name,
            duration_seconds=self.duration_seconds,
            explicit=self.isExplicit,
            artwork=self.artwork(),
        )


class _Album(_Raw):
    browseId: Annotated[str, Field(pattern=r"^MPREb_[A-Za-z0-9_-]{1,64}$")]  # noqa: N815
    title: _Text
    artists: list[_Credit] = []
    year: Annotated[int | None, BeforeValidator(_year)] = None
    isExplicit: bool = False  # noqa: N815

    def result(self) -> AlbumResult:
        return AlbumResult(
            album_id=self.browseId,
            title=self.title,
            artists=tuple(artist.credit() for artist in self.artists),
            year=self.year,
            explicit=self.isExplicit,
            artwork=self.artwork(),
        )


class _Artist(_Raw):
    """Listé (`browseId`, `artist`) ou meilleur résultat (`artists[0]`)."""

    browseId: Annotated[str, Field(pattern=_CHANNEL_ID)]  # noqa: N815
    artist: _Text

    def result(self) -> ArtistResult:
        return ArtistResult(artist_id=self.browseId, name=self.artist, artwork=self.artwork())


class _Playlist(_Raw):
    browseId: Annotated[str, Field(pattern=r"^VL[A-Za-z0-9_-]{2,64}$")]  # noqa: N815
    title: _Text
    author: Annotated[str, Field(max_length=500)] | None = None

    def result(self) -> PlaylistResult:
        return PlaylistResult(
            playlist_id=self.browseId.removeprefix(_PLAYLIST_PREFIX),
            title=self.title,
            author=self.author or None,
            artwork=self.artwork(),
        )


_MODELS: Final[Mapping[str, type[_Track | _Album | _Artist | _Playlist]]] = {
    "song": _Track,
    "video": _Track,
    "album": _Album,
    "artist": _Artist,
    "playlist": _Playlist,
}


def parse_results(raw_results: Iterable[object]) -> tuple[SearchResult, ...]:
    """Résultats lisibles, dans l'ordre reçu ; podcasts, profils et invalides écartés."""
    parsed = (_parse(raw) for raw in raw_results)
    return tuple(result for result in parsed if result is not None)


def _parse(raw: object) -> SearchResult | None:
    if not isinstance(raw, dict):
        return None
    model = _MODELS.get(str(raw.get("resultType")))
    if model is None:
        return None
    try:
        return model.model_validate(_top_artist(raw)).result()
    except ValidationError:
        return None


def _top_artist(raw: dict[str, Any]) -> dict[str, Any]:
    """Le meilleur résultat « artiste » n'a ni `browseId` ni `artist` : ils sont dans
    `artists[0]`."""
    artists = raw.get("artists")
    if raw.get("resultType") != "artist" or "browseId" in raw or not artists:
        return raw
    first = artists[0] if isinstance(artists[0], dict) else {}
    return {**raw, "browseId": first.get("id"), "artist": first.get("name")}
