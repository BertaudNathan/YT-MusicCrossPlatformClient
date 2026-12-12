import pytest
from fastapi.testclient import TestClient

from tests.fakes import FakeCatalog, FakeVerifier
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.catalog import SearchSuggestions

_BEARER = {"Authorization": "Bearer ya29.access"}
_PATH = "/v1/search/suggestions"
_SUGGESTIONS = SearchSuggestions.of(["daft punk", "daft punk get lucky"])


def _client(catalog: FakeCatalog, verifier: FakeVerifier | None = None) -> TestClient:
    app = create_app(catalog=catalog, token_verifier=verifier or FakeVerifier(), env={})
    return TestClient(app, raise_server_exceptions=False)


def test_should_return_the_suggestions_of_youtube_music() -> None:
    catalog, verifier = FakeCatalog(suggestions=_SUGGESTIONS), FakeVerifier()

    response = _client(catalog, verifier).get(
        _PATH, params={"q": " daft "}, headers={**_BEARER, "Accept-Language": "fr-FR"}
    )

    assert response.status_code == 200
    assert response.json() == {
        "query": "daft",
        "suggestions": ["daft punk", "daft punk get lucky"],
    }
    assert verifier.tokens == ["ya29.access"]
    assert catalog.suggested == [("daft", "fr")]


def test_should_answer_401_without_suggesting_when_google_rejects_the_token() -> None:
    catalog = FakeCatalog(suggestions=_SUGGESTIONS)

    response = _client(catalog, FakeVerifier(accepted=False)).get(
        _PATH, params={"q": "x"}, headers=_BEARER
    )

    assert (response.status_code, response.json()["code"]) == (401, "token_rejected")
    assert catalog.suggested == []


def test_should_answer_503_when_sign_in_is_not_configured() -> None:
    app = create_app(catalog=FakeCatalog(suggestions=_SUGGESTIONS), env={})

    response = TestClient(app).get(_PATH, params={"q": "x"}, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (503, "oauth_not_configured")


def test_should_answer_502_when_youtube_music_is_unavailable() -> None:
    response = _client(FakeCatalog()).get(_PATH, params={"q": "x"}, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (502, "oauth_unavailable")


@pytest.mark.parametrize("params", [{}, {"q": "  "}, {"q": "a\x00b"}, {"q": "x" * 201}])
def test_should_refuse_an_invalid_text_by_naming_the_parameter(params: dict[str, str]) -> None:
    catalog = FakeCatalog(suggestions=_SUGGESTIONS)

    response = _client(catalog).get(_PATH, params=params, headers=_BEARER)

    assert response.status_code == 422
    assert {error["parameter"] for error in response.json()["errors"]} == {"q"}
    assert catalog.suggested == []
