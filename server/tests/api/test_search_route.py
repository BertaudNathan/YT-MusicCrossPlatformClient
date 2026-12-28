import pytest
from fastapi.testclient import TestClient

from tests.fakes import FakeCatalog, FakeVerifier
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.catalog import (
    AlbumResult,
    ArtistCredit,
    ArtistResult,
    Artwork,
    PlaylistResult,
    SearchFilter,
    SearchResults,
    TrackResult,
)

_BEARER = {"Authorization": "Bearer ya29.access"}
_ART = Artwork("https://yt3.googleusercontent.com/a=w544")
_DAFT_PUNK = ArtistCredit(name="Daft Punk", artist_id="UCRr1xG_2WIDs18a6cIiCxeA")
_RESULTS = SearchResults(
    (
        ArtistResult(artist_id="UCRr1xG_2WIDs18a6cIiCxeA", name="Daft Punk", artwork=_ART),
        TrackResult(
            video_id="khnokW3Mw24",
            title="Instant Crush",
            type="song",
            artists=(_DAFT_PUNK, ArtistCredit(name="Julian Casablancas")),
            album_title="Random Access Memories",
            album_id="MPREb_K8qWMWVqXGi",
            duration_seconds=338,
        ),
        AlbumResult(album_id="MPREb_K8qWMWVqXGi", title="RAM", artists=(_DAFT_PUNK,), year=2013),
        PlaylistResult(playlist_id="PLGfGJFH5ltY8", title="daft punk"),
    )
)


def _client(catalog: FakeCatalog, verifier: FakeVerifier | None = None) -> TestClient:
    app = create_app(catalog=catalog, token_verifier=verifier or FakeVerifier(), env={})
    return TestClient(app, raise_server_exceptions=False)


def test_should_return_the_results_in_the_order_of_youtube_music() -> None:
    catalog, verifier = FakeCatalog(_RESULTS), FakeVerifier()

    response = _client(catalog, verifier).get(
        "/v1/search", params={"q": " daft punk "}, headers=_BEARER
    )

    assert response.status_code == 200
    body = response.json()
    assert (body["query"], body["filter"]) == ("daft punk", "all")
    assert [r["kind"] for r in body["results"]] == ["artist", "track", "album", "playlist"]
    assert body["results"][1] == {
        "kind": "track",
        "type": "song",
        "videoId": "khnokW3Mw24",
        "title": "Instant Crush",
        "artists": [
            {"name": "Daft Punk", "artistId": "UCRr1xG_2WIDs18a6cIiCxeA"},
            {"name": "Julian Casablancas", "artistId": None},
        ],
        "albumTitle": "Random Access Memories",
        "albumId": "MPREb_K8qWMWVqXGi",
        "durationSeconds": 338,
        "explicit": False,
        "artwork": None,
    }
    assert verifier.tokens == ["ya29.access"]
    assert catalog.searches == [("daft punk", SearchFilter.ALL, "en")]


@pytest.mark.parametrize(
    ("accept_language", "language"),
    [("fr-FR,fr;q=0.9,en;q=0.8", "fr"), ("de-DE,en;q=0.5", "en"), ("de", "en"), ("", "en")],
)
def test_should_ask_youtube_music_in_the_language_of_the_app(
    accept_language: str, language: str
) -> None:
    catalog = FakeCatalog(SearchResults(()))

    _client(catalog).get(
        "/v1/search",
        params={"q": "x", "filter": "albums"},
        headers={**_BEARER, "Accept-Language": accept_language},
    )

    assert catalog.searches == [("x", SearchFilter.ALBUMS, language)]


def test_should_answer_401_without_searching_when_google_rejects_the_token() -> None:
    catalog = FakeCatalog(_RESULTS)

    response = _client(catalog, FakeVerifier(accepted=False)).get(
        "/v1/search", params={"q": "x"}, headers=_BEARER
    )

    assert (response.status_code, response.json()["code"]) == (401, "token_rejected")
    assert catalog.searches == []


def test_should_answer_502_when_google_cannot_verify_the_token() -> None:
    response = _client(FakeCatalog(_RESULTS), FakeVerifier(accepted=None)).get(
        "/v1/search", params={"q": "x"}, headers=_BEARER
    )

    assert (response.status_code, response.json()["code"]) == (502, "oauth_unavailable")


def test_should_answer_503_when_sign_in_is_not_configured() -> None:
    app = create_app(catalog=FakeCatalog(_RESULTS), env={})

    response = TestClient(app).get("/v1/search", params={"q": "x"}, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (503, "oauth_not_configured")


def test_should_answer_401_without_searching_when_the_token_is_missing() -> None:
    catalog = FakeCatalog(_RESULTS)

    response = _client(catalog).get("/v1/search", params={"q": "x"})

    assert (response.status_code, response.json()["code"]) == (401, "missing_token")
    assert catalog.searches == []


def test_should_answer_502_when_youtube_music_is_unavailable() -> None:
    response = _client(FakeCatalog(None)).get("/v1/search", params={"q": "x"}, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (502, "oauth_unavailable")


@pytest.mark.parametrize(
    "params",
    [
        {},
        {"q": ""},
        {"q": "   "},
        {"q": "a\x00b"},
        {"q": "x" * 201},
        {"q": "x", "filter": "podcasts"},
    ],
)
def test_should_refuse_an_invalid_query_by_naming_the_parameter(params: dict[str, str]) -> None:
    catalog = FakeCatalog(_RESULTS)

    response = _client(catalog).get("/v1/search", params=params, headers=_BEARER)

    assert response.status_code == 422
    assert {error["parameter"] for error in response.json()["errors"]} <= {"q", "filter"}
    assert catalog.searches == []
