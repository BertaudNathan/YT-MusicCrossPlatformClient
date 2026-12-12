"""Routes `GET /v1/search` (US-SEARCH-01) et `GET /v1/search/suggestions` (US-SEARCH-02) :
recherche dans le catalogue YouTube Music et suggestions pendant la saisie."""

from typing import Annotated, Final, Literal

from fastapi import APIRouter, Depends, Header, Query, Request
from pydantic import AfterValidator, BaseModel, ConfigDict
from pydantic.alias_generators import to_camel

from ytmusic_server.api.bearer import access_token
from ytmusic_server.api.problems import ApiProblemError, ProblemCode
from ytmusic_server.application.search_catalog import SearchCatalog
from ytmusic_server.application.suggest_searches import SuggestSearches
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import (
    MAX_QUERY_LENGTH,
    AlbumResult,
    ArtistCredit,
    ArtistResult,
    PlaylistResult,
    SearchFilter,
    SearchQuery,
    SearchResult,
    TrackResult,
)

router = APIRouter(prefix="/v1", tags=["catalog"])
# Langues de l'app (i18n.md) ; YouTube Music répond en anglais pour les autres.
_LANGUAGES: Final = ("fr", "en")
_DEFAULT_LANGUAGE: Final = "en"


class _Model(BaseModel):
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)


class CreditBody(_Model):
    name: str
    artist_id: str | None


class TrackBody(_Model):
    kind: Literal["track"] = "track"
    type: Literal["song", "video"]
    video_id: str
    title: str
    artists: list[CreditBody]
    album_title: str | None
    duration_seconds: int | None
    explicit: bool
    artwork: str | None


class AlbumBody(_Model):
    kind: Literal["album"] = "album"
    album_id: str
    title: str
    artists: list[CreditBody]
    year: int | None
    explicit: bool
    artwork: str | None


class ArtistBody(_Model):
    kind: Literal["artist"] = "artist"
    artist_id: str
    name: str
    artwork: str | None


class PlaylistBody(_Model):
    kind: Literal["playlist"] = "playlist"
    playlist_id: str
    title: str
    author: str | None
    artwork: str | None


class SearchResponse(_Model):
    query: str
    filter: SearchFilter
    results: list[TrackBody | AlbumBody | ArtistBody | PlaylistBody]


class SuggestionsResponse(_Model):
    query: str
    suggestions: list[str]


def _visible(raw: str) -> str:
    """Refus au même titre qu'un paramètre absent : 422 qui nomme `q`."""
    if SearchQuery.of(raw) is None:
        raise ValueError("Expected visible text without control characters")
    return raw


def get_search_catalog(request: Request) -> SearchCatalog:
    """Sans client OAuth configuré, aucun jeton ne peut être vérifié : 503."""
    use_case: SearchCatalog | None = request.app.state.search_catalog
    if use_case is None:
        raise ApiProblemError(ProblemCode.OAUTH_NOT_CONFIGURED)
    return use_case


def get_suggest_searches(request: Request) -> SuggestSearches:
    """Sans client OAuth configuré, aucun jeton ne peut être vérifié : 503."""
    use_case: SuggestSearches | None = request.app.state.suggest_searches
    if use_case is None:
        raise ApiProblemError(ProblemCode.OAUTH_NOT_CONFIGURED)
    return use_case


def language_of(accept_language: str) -> str:
    """Première langue de l'app citée par `Accept-Language`, dans l'ordre du client."""
    for entry in accept_language.split(","):
        primary = entry.split(";")[0].strip().split("-")[0].lower()
        if primary in _LANGUAGES:
            return primary
    return _DEFAULT_LANGUAGE


@router.get("/search", response_model_by_alias=True)
def search(
    token: Annotated[str, Depends(access_token)],
    q: Annotated[str, Query(max_length=MAX_QUERY_LENGTH), AfterValidator(_visible)],
    use_case: Annotated[SearchCatalog, Depends(get_search_catalog)],
    search_filter: Annotated[SearchFilter, Query(alias="filter")] = SearchFilter.ALL,
    accept_language: Annotated[str, Header(max_length=256)] = "",
) -> SearchResponse:
    """Bloquant (ytmusicapi) : FastAPI l'exécute hors de la boucle d'évènements."""
    query = SearchQuery(q.strip())
    outcome = use_case(token, query, search_filter, language_of(accept_language))
    if isinstance(outcome, TokenRejected):
        raise ApiProblemError(ProblemCode.TOKEN_REJECTED)
    results = [_body(item) for item in outcome.items]
    return SearchResponse(query=query.text, filter=search_filter, results=results)


@router.get("/search/suggestions", response_model_by_alias=True)
def suggest(
    token: Annotated[str, Depends(access_token)],
    q: Annotated[str, Query(max_length=MAX_QUERY_LENGTH), AfterValidator(_visible)],
    use_case: Annotated[SuggestSearches, Depends(get_suggest_searches)],
    accept_language: Annotated[str, Header(max_length=256)] = "",
) -> SuggestionsResponse:
    """Bloquant (ytmusicapi) : FastAPI l'exécute hors de la boucle d'évènements."""
    query = SearchQuery(q.strip())
    outcome = use_case(token, query, language_of(accept_language))
    if isinstance(outcome, TokenRejected):
        raise ApiProblemError(ProblemCode.TOKEN_REJECTED)
    return SuggestionsResponse(query=query.text, suggestions=[item.text for item in outcome.items])


def _body(result: SearchResult) -> TrackBody | AlbumBody | ArtistBody | PlaylistBody:
    artwork = None if result.artwork is None else result.artwork.url
    match result:
        case TrackResult():
            return _track(result, artwork)
        case AlbumResult():
            return AlbumBody(
                album_id=result.album_id,
                title=result.title,
                artists=_credits(result.artists),
                year=result.year,
                explicit=result.explicit,
                artwork=artwork,
            )
        case ArtistResult():
            return ArtistBody(artist_id=result.artist_id, name=result.name, artwork=artwork)
        case PlaylistResult():
            return PlaylistBody(
                playlist_id=result.playlist_id,
                title=result.title,
                author=result.author,
                artwork=artwork,
            )


def _track(track: TrackResult, artwork: str | None) -> TrackBody:
    return TrackBody(
        type=track.type,
        video_id=track.video_id,
        title=track.title,
        artists=_credits(track.artists),
        album_title=track.album_title,
        duration_seconds=track.duration_seconds,
        explicit=track.explicit,
        artwork=artwork,
    )


def _credits(artists: tuple[ArtistCredit, ...]) -> list[CreditBody]:
    return [CreditBody(name=artist.name, artist_id=artist.artist_id) for artist in artists]
