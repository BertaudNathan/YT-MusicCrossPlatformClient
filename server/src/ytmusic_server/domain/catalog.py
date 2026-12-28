"""Catalogue YouTube Music : recherche (US-SEARCH-01 et 02), pages album et artiste
(US-LIBRARY-05).

Ce que cherche l'utilisateur est une donnée personnelle : jamais journalisée, absente des
`repr`.
"""

import re
from collections.abc import Iterable
from dataclasses import dataclass, field
from enum import StrEnum
from typing import Final, Literal, Protocol
from urllib.parse import urlsplit

from ytmusic_server.domain.account import TokenRejected

MAX_QUERY_LENGTH: Final = 200
MAX_SUGGESTIONS: Final = 10
_MAX_URL_LENGTH: Final = 2048
_CONTROL: Final = re.compile(r"[\x00-\x1f\x7f]")
# Pochettes servies par Google uniquement : l'app les télécharge (securite.md, A10).
_ARTWORK_HOSTS: Final = ("googleusercontent.com", "ytimg.com", "ggpht.com")


class SearchFilter(StrEnum):
    ALL = "all"
    SONGS = "songs"
    VIDEOS = "videos"
    ALBUMS = "albums"
    ARTISTS = "artists"
    PLAYLISTS = "playlists"


@dataclass(frozen=True, slots=True)
class SearchQuery:
    """Texte recherché, sans caractère de contrôle, de 1 à 200 caractères."""

    text: str = field(repr=False)

    @classmethod
    def of(cls, raw: str) -> "SearchQuery | None":
        text = raw.strip()
        if not 0 < len(text) <= MAX_QUERY_LENGTH or _CONTROL.search(text):
            return None
        return cls(text)


@dataclass(frozen=True, slots=True)
class Artwork:
    """Pochette en HTTPS, sur un domaine d'images de Google."""

    url: str

    @classmethod
    def of(cls, url: str) -> "Artwork | None":
        if len(url) > _MAX_URL_LENGTH:
            return None
        parts = urlsplit(url)
        host = parts.hostname or ""
        if parts.scheme != "https" or parts.port or parts.username or not _is_google(host):
            return None
        return cls(url)


def _is_google(host: str) -> bool:
    return any(host == root or host.endswith("." + root) for root in _ARTWORK_HOSTS)


@dataclass(frozen=True, slots=True)
class ArtistCredit:
    """Artiste crédité ; sans identifiant quand YouTube Music n'en donne pas.

    Sa photo n'est connue que pour les titres du compte (ADR 0027)."""

    name: str
    artist_id: str | None = None
    artwork: Artwork | None = None


@dataclass(frozen=True, slots=True)
class TrackResult:
    """Titre (`song`) ou clip (`video`), lisible par son `video_id`."""

    video_id: str
    title: str
    type: Literal["song", "video"]
    artists: tuple[ArtistCredit, ...] = ()
    album_title: str | None = None
    album_id: str | None = None
    duration_seconds: int | None = None
    explicit: bool = False
    artwork: Artwork | None = None


@dataclass(frozen=True, slots=True)
class AlbumResult:
    album_id: str
    title: str
    artists: tuple[ArtistCredit, ...] = ()
    year: int | None = None
    explicit: bool = False
    artwork: Artwork | None = None


@dataclass(frozen=True, slots=True)
class ArtistResult:
    artist_id: str
    name: str
    artwork: Artwork | None = None


@dataclass(frozen=True, slots=True)
class PlaylistResult:
    playlist_id: str
    title: str
    author: str | None = None
    artwork: Artwork | None = None


type SearchResult = TrackResult | AlbumResult | ArtistResult | PlaylistResult


@dataclass(frozen=True, slots=True)
class SearchResults:
    """Résultats dans l'ordre de YouTube Music (meilleur résultat d'abord)."""

    items: tuple[SearchResult, ...]


type SearchOutcome = SearchResults | TokenRejected


@dataclass(frozen=True, slots=True)
class SearchSuggestions:
    """Recherches suggérées pour un début de texte, dans l'ordre de YouTube Music."""

    items: tuple[SearchQuery, ...]

    @classmethod
    def of(cls, texts: Iterable[str]) -> "SearchSuggestions":
        """Les textes invalides et les doublons (casse comprise) sont écartés ; 10 au plus."""
        kept: dict[str, SearchQuery] = {}
        for text in texts:
            query = SearchQuery.of(text)
            if query is not None and len(kept) < MAX_SUGGESTIONS:
                kept.setdefault(query.text.casefold(), query)
        return cls(tuple(kept.values()))


type SuggestOutcome = SearchSuggestions | TokenRejected


@dataclass(frozen=True, slots=True)
class AlbumTrack:
    """Titre d'un album ; sa pochette est celle de l'album."""

    video_id: str
    title: str
    artists: tuple[ArtistCredit, ...] = ()
    track_number: int | None = None
    duration_seconds: int | None = None
    explicit: bool = False


@dataclass(frozen=True, slots=True)
class AlbumPage:
    """Album ou single et ses titres disponibles, dans l'ordre (US-LIBRARY-05)."""

    album_id: str
    title: str
    artists: tuple[ArtistCredit, ...] = ()
    year: int | None = None
    explicit: bool = False
    artwork: Artwork | None = None
    tracks: tuple[AlbumTrack, ...] = ()


@dataclass(frozen=True, slots=True)
class ArtistPage:
    """Artiste, ses titres les plus écoutés, ses albums et ses singles (US-LIBRARY-05)."""

    artist_id: str
    name: str
    description: str | None = None
    artwork: Artwork | None = None
    top_tracks: tuple[TrackResult, ...] = ()
    albums: tuple[AlbumResult, ...] = ()
    singles: tuple[AlbumResult, ...] = ()


@dataclass(frozen=True, slots=True)
class CatalogItemNotFound:
    """Album ou artiste inconnu de YouTube Music."""


type AlbumOutcome = AlbumPage | CatalogItemNotFound | TokenRejected
type ArtistOutcome = ArtistPage | CatalogItemNotFound | TokenRejected


class Catalog(Protocol):
    """Catalogue public, interrogé sans compte (ADR 0010 ; implémenté dans l'infrastructure).

    Lève `OAuthUnavailableError` si YouTube Music est injoignable."""

    def search(
        self, query: SearchQuery, search_filter: SearchFilter, language: str
    ) -> SearchResults: ...

    def suggest(self, query: SearchQuery, language: str) -> SearchSuggestions: ...

    def album(self, album_id: str, language: str) -> AlbumPage | CatalogItemNotFound: ...

    def artist(self, artist_id: str, language: str) -> ArtistPage | CatalogItemNotFound: ...
