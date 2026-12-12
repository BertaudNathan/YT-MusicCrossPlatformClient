"""Conversion des résultats bruts de `YTMusic.search` en résultats du domaine.

Toute réponse de YouTube Music est une entrée externe : un résultat dont un champ manque
ou n'a pas le format attendu est écarté, jamais transmis à l'app."""

from collections.abc import Iterable, Mapping
from typing import Annotated, Any, Final, Literal

from pydantic import Field, ValidationError

from ytmusic_server.domain.catalog import ArtistResult, PlaylistResult, SearchResult, TrackResult
from ytmusic_server.infrastructure.ytmusic_models import (
    CHANNEL_ID,
    AlbumItem,
    AlbumRef,
    Credit,
    Illustrated,
    Seconds,
    Text,
    VideoId,
    credits_of,
)

_PLAYLIST_PREFIX: Final = "VL"


class _Track(Illustrated):
    resultType: Literal["song", "video"]  # noqa: N815 — nom du champ de ytmusicapi
    videoId: VideoId  # noqa: N815
    title: Text
    artists: list[Credit] | None = None
    album: AlbumRef | None = None
    duration_seconds: Seconds = None
    isExplicit: bool = False  # noqa: N815

    def result(self) -> TrackResult:
        return TrackResult(
            video_id=self.videoId,
            title=self.title,
            type=self.resultType,
            artists=credits_of(self.artists),
            album_title=None if self.album is None else self.album.name,
            album_id=None if self.album is None else self.album.album_id(),
            duration_seconds=self.duration_seconds,
            explicit=self.isExplicit,
            artwork=self.artwork(),
        )


class _Artist(Illustrated):
    """Listé (`browseId`, `artist`) ou meilleur résultat (`artists[0]`)."""

    browseId: Annotated[str, Field(pattern=CHANNEL_ID)]  # noqa: N815
    artist: Text

    def result(self) -> ArtistResult:
        return ArtistResult(artist_id=self.browseId, name=self.artist, artwork=self.artwork())


class _Playlist(Illustrated):
    browseId: Annotated[str, Field(pattern=r"^VL[A-Za-z0-9_-]{2,64}$")]  # noqa: N815
    title: Text
    author: Annotated[str, Field(max_length=500)] | None = None

    def result(self) -> PlaylistResult:
        return PlaylistResult(
            playlist_id=self.browseId.removeprefix(_PLAYLIST_PREFIX),
            title=self.title,
            author=self.author or None,
            artwork=self.artwork(),
        )


_MODELS: Final[Mapping[str, type[_Track | AlbumItem | _Artist | _Playlist]]] = {
    "song": _Track,
    "video": _Track,
    "album": AlbumItem,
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
