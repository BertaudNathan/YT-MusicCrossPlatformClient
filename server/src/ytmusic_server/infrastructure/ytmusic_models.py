"""Briques de validation des réponses de ytmusicapi, communes à la recherche et aux pages.

Toute réponse de YouTube Music est une entrée externe : un champ manquant ou mal formé
invalide l'élément, qui est alors écarté."""

import re
from collections.abc import Callable
from typing import Annotated, Final

from pydantic import BaseModel, BeforeValidator, Field

from ytmusic_server.domain.catalog import AlbumResult, ArtistCredit, Artwork, TrackResult

CHANNEL_ID: Final = r"^UC[A-Za-z0-9_-]{22}$"
ALBUM_ID: Final = r"^MPREb_[A-Za-z0-9_-]{1,64}$"
# Clip officiel ou vidéo mise en ligne : un clip, pas un titre audio.
_VIDEO_TYPES: Final = ("MUSIC_VIDEO_TYPE_OMV", "MUSIC_VIDEO_TYPE_UGC")
_ALBUM_ID: Final = re.compile(ALBUM_ID)
# Taille demandée à Google : nette pour la pochette du lecteur plein écran sur un
# téléphone dense ; YouTube Music n'en donne souvent que de 60 à 120 pixels.
_ARTWORK_SIDE: Final = 1080
# Les images de googleusercontent.com et ggpht.com portent leur taille en fin
# d'adresse : « =w60-h60-… » ou « =s88-… ».
_GOOGLE_SIZE: Final = re.compile(r"=(?:w\d+-h\d+|s\d+)(?=-|$)")


def or_none(pattern: str) -> Callable[[object], object]:
    """Un identifiant d'artiste mal formé n'invalide pas l'élément : il est oublié."""
    compiled = re.compile(pattern)
    return lambda value: value if isinstance(value, str) and compiled.fullmatch(value) else None


def _year(value: object) -> object:
    return int(value) if isinstance(value, str) and value.isdigit() else None


type Text = Annotated[str, Field(min_length=1, max_length=500)]
type VideoId = Annotated[str, Field(pattern=r"^[A-Za-z0-9_-]{11}$")]
type Year = Annotated[int | None, BeforeValidator(_year)]
type Seconds = Annotated[int, Field(ge=0)] | None


class Thumbnail(BaseModel):
    url: str
    width: int = 0


class Credit(BaseModel):
    name: Text
    id: Annotated[str | None, BeforeValidator(or_none(CHANNEL_ID))] = None

    def credit(self) -> ArtistCredit:
        return ArtistCredit(name=self.name, artist_id=self.id)


def credits_of(artists: list[Credit] | None) -> tuple[ArtistCredit, ...]:
    return tuple(artist.credit() for artist in artists or ())


class Named(BaseModel):
    name: Text


class AlbumRef(Named):
    """Album d'un titre ; un identifiant mal formé est ignoré, le titre gardé."""

    id: str | None = None

    def album_id(self) -> str | None:
        return self.id if self.id is not None and _ALBUM_ID.fullmatch(self.id) else None


class Illustrated(BaseModel):
    """Élément avec pochette : la plus grande servie, demandée en grand."""

    thumbnails: list[Thumbnail] | None = None

    def artwork(self) -> Artwork | None:
        best = max(self.thumbnails or (), key=lambda thumbnail: thumbnail.width, default=None)
        return None if best is None else Artwork.of(_sharp(best.url))


def _sharp(url: str) -> str:
    """La même image, demandée en grand ; une image vidéo (ytimg.com) reste telle quelle."""
    side = _ARTWORK_SIDE
    return _GOOGLE_SIZE.sub(
        lambda size: f"=w{side}-h{side}" if size[0].startswith("=w") else f"=s{side}", url, count=1
    )


class AlbumItem(Illustrated):
    """Album d'une liste : résultat de recherche ou album d'un artiste."""

    browseId: Annotated[str, Field(pattern=ALBUM_ID)]  # noqa: N815
    title: Text
    artists: list[Credit] | None = None
    year: Year = None
    isExplicit: bool = False  # noqa: N815

    def result(self) -> AlbumResult:
        return AlbumResult(
            album_id=self.browseId,
            title=self.title,
            artists=credits_of(self.artists),
            year=self.year,
            explicit=self.isExplicit,
            artwork=self.artwork(),
        )


class TrackItem(Illustrated):
    """Titre ou clip d'une liste : page d'un artiste ou radio."""

    videoId: VideoId  # noqa: N815
    title: Text
    videoType: str | None = None  # noqa: N815
    artists: list[Credit] | None = None
    album: AlbumRef | None = None
    duration_seconds: Seconds = None
    isExplicit: bool = False  # noqa: N815

    def result(self) -> TrackResult:
        return TrackResult(
            video_id=self.videoId,
            title=self.title,
            type="video" if self.videoType in _VIDEO_TYPES else "song",
            artists=credits_of(self.artists),
            album_title=None if self.album is None else self.album.name,
            album_id=None if self.album is None else self.album.album_id(),
            duration_seconds=self.duration_seconds,
            explicit=self.isExplicit,
            artwork=self.artwork(),
        )
