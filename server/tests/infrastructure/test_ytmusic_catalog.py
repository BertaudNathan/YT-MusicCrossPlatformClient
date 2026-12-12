from typing import Any

import pytest
import requests
from ytmusicapi import YTMusic
from ytmusicapi.auth.types import AuthType
from ytmusicapi.exceptions import YTMusicServerError, YTMusicUserError

from tests.infrastructure import ytmusic_samples as raw
from ytmusic_server.domain.catalog import (
    SearchFilter,
    SearchQuery,
    SearchResults,
    SearchSuggestions,
    TrackResult,
)
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.ytmusic_catalog import YTMusicCatalog, open_ytmusic

_QUERY = SearchQuery("daft punk")


class FakeClient:
    def __init__(self, outcome: list[Any] | Exception) -> None:
        self._outcome = outcome
        self.calls: list[tuple[str, str | None, int]] = []
        self.suggested: list[str] = []
        self.closed = False

    def __enter__(self) -> "FakeClient":
        return self

    def __exit__(self, *_: object) -> None:
        self.closed = True

    def search(
        self,
        query: str,
        *,
        filter: str | None,  # noqa: A002 — nom imposé par ytmusicapi
        limit: int,
    ) -> list[dict[str, Any]]:
        self.calls.append((query, filter, limit))
        if isinstance(self._outcome, Exception):
            raise self._outcome
        return self._outcome

    def get_search_suggestions(self, query: str) -> list[Any]:
        self.suggested.append(query)
        if isinstance(self._outcome, Exception):
            raise self._outcome
        return self._outcome


class FakeFactory:
    def __init__(self, client: FakeClient) -> None:
        self.client = client
        self.opened: list[str] = []

    def __call__(self, language: str) -> FakeClient:
        self.opened.append(language)
        return self.client


def _search(
    outcome: list[dict[str, Any]] | Exception, search_filter: SearchFilter = SearchFilter.ALL
) -> tuple[object, FakeFactory]:
    factory = FakeFactory(FakeClient(outcome))
    catalog = YTMusicCatalog(factory)
    return catalog.search(_QUERY, search_filter, "fr"), factory


def test_should_search_anonymously_in_the_language_of_the_app() -> None:
    outcome, factory = _search([raw.SONG])

    assert isinstance(outcome, SearchResults)
    assert [type(item) for item in outcome.items] == [TrackResult]
    assert factory.opened == ["fr"]
    assert factory.client.calls == [("daft punk", None, 20)]
    assert factory.client.closed, "session HTTP propre à la requête, refermée"


@pytest.mark.parametrize("search_filter", [f for f in SearchFilter if f is not SearchFilter.ALL])
def test_should_pass_the_filter_to_youtube_music(search_filter: SearchFilter) -> None:
    _, factory = _search([], search_filter)

    assert factory.client.calls == [("daft punk", search_filter.value, 20)]


@pytest.mark.parametrize(
    "error",
    [
        YTMusicServerError("Server returned HTTP 503: Service Unavailable.\n"),
        YTMusicServerError("Server returned HTTP 400: Bad Request.\n"),
        YTMusicServerError("Unexpected answer"),
        YTMusicServerError("Server returned HTTP 403: Forbidden.\n"),
        YTMusicUserError("Location not supported."),
        requests.ConnectionError("unreachable"),
        requests.Timeout("slow"),
    ],
)
def test_should_report_youtube_music_as_unavailable_without_the_query(error: Exception) -> None:
    with pytest.raises(OAuthUnavailableError) as raised:
        _search(error)

    assert "daft" not in str(raised.value)


def test_should_open_an_anonymous_client_with_its_own_session() -> None:
    with open_ytmusic("fr") as client:
        assert isinstance(client, YTMusic)
        assert client.language == "fr"
        assert client.auth_type == AuthType.UNAUTHORIZED


def _suggest(outcome: list[Any] | Exception) -> tuple[SearchSuggestions, FakeFactory]:
    factory = FakeFactory(FakeClient(outcome))
    return YTMusicCatalog(factory).suggest(SearchQuery("daft"), "fr"), factory


def test_should_suggest_anonymously_in_the_language_of_the_app() -> None:
    suggestions, factory = _suggest(["daft punk", "daft punk get lucky"])

    assert suggestions == SearchSuggestions.of(["daft punk", "daft punk get lucky"])
    assert factory.opened == ["fr"]
    assert factory.client.suggested == ["daft"]
    assert factory.client.closed


def test_should_skip_suggestions_that_are_not_text() -> None:
    suggestions, _ = _suggest(["daft punk", {"text": "x"}, None, 3])

    assert suggestions == SearchSuggestions.of(["daft punk"])


@pytest.mark.parametrize(
    "error",
    [YTMusicServerError("Server returned HTTP 503: x"), requests.Timeout("slow")],
)
def test_should_report_unavailable_suggestions_without_the_query(error: Exception) -> None:
    with pytest.raises(OAuthUnavailableError) as raised:
        _suggest(error)

    assert "daft" not in str(raised.value)
