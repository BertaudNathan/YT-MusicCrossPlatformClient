"""Recherche, suggestions et pages album et artiste de YouTube Music via ytmusicapi, sans compte
(ADR 0010).

YouTube Music refuse les jetons OAuth depuis août 2025 (ytmusicapi#813) : la recherche est
anonyme, donc non personnalisée. Une session HTTP neuve par requête : ytmusicapi y range des
cookies de visiteur, qui ne doivent pas passer d'un utilisateur à l'autre. Le texte recherché
n'apparaît dans aucune erreur."""

import re
from collections.abc import Callable, Iterator, Mapping
from contextlib import AbstractContextManager, contextmanager
from functools import partial
from typing import Any, Final, Literal, Protocol

import requests
from ytmusicapi import YTMusic
from ytmusicapi.exceptions import YTMusicError, YTMusicServerError

from ytmusic_server.domain.catalog import (
    AlbumPage,
    ArtistPage,
    CatalogItemNotFound,
    SearchFilter,
    SearchQuery,
    SearchResults,
    SearchSuggestions,
)
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.ytmusic_pages import parse_album, parse_artist
from ytmusic_server.infrastructure.ytmusic_results import parse_results

RESULT_LIMIT: Final = 20
_TIMEOUT_SECONDS: Final = 10.0
_HTTP_STATUS: Final = re.compile(r"HTTP (\d{3})")


type ApiFilter = Literal["songs", "videos", "albums", "artists", "playlists"]
_API_FILTERS: Final[dict[SearchFilter, ApiFilter | None]] = {
    SearchFilter.ALL: None,
    SearchFilter.SONGS: "songs",
    SearchFilter.VIDEOS: "videos",
    SearchFilter.ALBUMS: "albums",
    SearchFilter.ARTISTS: "artists",
    SearchFilter.PLAYLISTS: "playlists",
}


class YTMusicClient(Protocol):
    def search(
        self,
        query: str,
        *,
        filter: ApiFilter | None,  # noqa: A002 — nom imposé par ytmusicapi
        limit: int,
    ) -> list[dict[str, Any]]: ...

    def get_search_suggestions(self, query: str) -> list[Any]: ...

    def get_album(self, browseId: str) -> dict[str, Any]: ...  # noqa: N803 — nom de ytmusicapi

    def get_artist(self, channelId: str) -> dict[str, Any]: ...  # noqa: N803

    def get_watch_playlist(
        self,
        *,
        videoId: str | None = None,  # noqa: N803
        playlistId: str | None = None,  # noqa: N803
        limit: int = 25,
        radio: bool = False,
    ) -> Mapping[str, object]: ...

    def get_lyrics(self, browseId: str, timestamps: bool) -> Mapping[str, object] | None: ...  # noqa: N803


type ClientFactory = Callable[[str], AbstractContextManager[YTMusicClient]]


@contextmanager
def open_ytmusic(language: str) -> Iterator[YTMusicClient]:
    with requests.Session() as session:
        session.request = partial(session.request, timeout=_TIMEOUT_SECONDS)  # type: ignore[method-assign]
        yield YTMusic(requests_session=session, language=language)


class YTMusicCatalog:
    """Implémente `Catalog`."""

    def __init__(self, open_client: ClientFactory = open_ytmusic) -> None:
        self._open = open_client

    def search(
        self, query: SearchQuery, search_filter: SearchFilter, language: str
    ) -> SearchResults:
        api_filter = _API_FILTERS[search_filter]
        with unavailable_on_error(), self._open(language) as client:
            raw = client.search(query.text, filter=api_filter, limit=RESULT_LIMIT)
        return SearchResults(parse_results(raw))

    def suggest(self, query: SearchQuery, language: str) -> SearchSuggestions:
        """Seules les suggestions en texte simple sont gardées (entrée externe)."""
        with unavailable_on_error(), self._open(language) as client:
            raw = client.get_search_suggestions(query.text)
        return SearchSuggestions.of(text for text in raw if isinstance(text, str))

    def album(self, album_id: str, language: str) -> AlbumPage | CatalogItemNotFound:
        raw = self._page(language, lambda client: client.get_album(album_id))
        return _readable(raw, lambda page: parse_album(page, album_id))

    def artist(self, artist_id: str, language: str) -> ArtistPage | CatalogItemNotFound:
        raw = self._page(language, lambda client: client.get_artist(artist_id))
        return _readable(raw, lambda page: parse_artist(page, artist_id))

    def _page(
        self, language: str, fetch: Callable[[YTMusicClient], object]
    ) -> object | CatalogItemNotFound:
        """ytmusicapi lève `KeyError` quand YouTube Music ne connaît pas la page."""
        with unavailable_on_error(), self._open(language) as client:
            try:
                return fetch(client)
            except KeyError:
                return CatalogItemNotFound()


def _readable[P](raw: object, parse: Callable[[object], P | None]) -> P | CatalogItemNotFound:
    if isinstance(raw, CatalogItemNotFound):
        return raw
    page = parse(raw)
    if page is None:
        raise OAuthUnavailableError("YouTube Music page not understood")
    return page


@contextmanager
def unavailable_on_error() -> Iterator[None]:
    """Toute panne de YouTube Music devient `OAuthUnavailableError`, sans le texte saisi."""
    try:
        yield
    except YTMusicServerError as error:
        raise OAuthUnavailableError(f"YouTube Music error (HTTP {_status(error)})") from None
    except (YTMusicError, requests.RequestException) as error:
        reason = type(error).__name__
        raise OAuthUnavailableError(f"YouTube Music unreachable ({reason})") from None


def _status(error: YTMusicServerError) -> int | None:
    match = _HTTP_STATUS.search(str(error))
    return None if match is None else int(match.group(1))
