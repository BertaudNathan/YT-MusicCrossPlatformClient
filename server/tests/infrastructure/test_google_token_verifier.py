from urllib.parse import parse_qs

import httpx2
import pytest

from ytmusic_server.domain.account import TokenAccepted, TokenRejected
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.google_token_verifier import GoogleTokenVerifier

_CLIENT_ID = "123-tv.apps.googleusercontent.com"
_YOUTUBE = "https://www.googleapis.com/auth/youtube"
_VALID = {"aud": _CLIENT_ID, "azp": _CLIENT_ID, "scope": _YOUTUBE, "expires_in": "3599"}


def _verifier(
    status: int, payload: object, sent: list[httpx2.Request] | None = None
) -> GoogleTokenVerifier:
    def handler(request: httpx2.Request) -> httpx2.Response:
        if sent is not None:
            sent.append(request)
        return httpx2.Response(status, json=payload)

    http = httpx2.Client(transport=httpx2.MockTransport(handler))
    return GoogleTokenVerifier(_CLIENT_ID, http)


def test_should_accept_a_youtube_token_issued_to_our_client() -> None:
    sent: list[httpx2.Request] = []

    outcome = _verifier(200, _VALID, sent).verify("ya29.access")

    assert outcome == TokenAccepted()
    assert (sent[0].method, sent[0].url.host, sent[0].url.path) == (
        "POST",
        "oauth2.googleapis.com",
        "/tokeninfo",
    )
    assert sent[0].url.query == b"", "le jeton ne doit jamais figurer dans une URL"
    assert parse_qs(sent[0].content.decode()) == {"access_token": ["ya29.access"]}


@pytest.mark.parametrize(
    "payload",
    [
        {**_VALID, "aud": "999-other.apps.googleusercontent.com"},
        {**_VALID, "scope": "openid email"},
        {**_VALID, "scope": f"{_YOUTUBE}.readonly"},
        {"aud": _CLIENT_ID},
        {},
    ],
)
def test_should_reject_a_token_issued_to_another_app_or_without_youtube(payload: object) -> None:
    assert _verifier(200, payload).verify("ya29.access") == TokenRejected()


def test_should_reject_a_token_google_does_not_know() -> None:
    payload = {"error": "invalid_token", "error_description": "Invalid Value"}

    assert _verifier(400, payload).verify("ya29.expired") == TokenRejected()


@pytest.mark.parametrize("status", [429, 500, 503])
def test_should_report_google_as_unavailable(status: int) -> None:
    with pytest.raises(OAuthUnavailableError) as raised:
        _verifier(status, {"error": "backend"}).verify("ya29.secret")

    assert "ya29" not in str(raised.value)


def test_should_report_google_as_unreachable() -> None:
    def handler(request: httpx2.Request) -> httpx2.Response:
        raise httpx2.ConnectError("unreachable", request=request)

    verifier = GoogleTokenVerifier(
        _CLIENT_ID, httpx2.Client(transport=httpx2.MockTransport(handler))
    )

    with pytest.raises(OAuthUnavailableError):
        verifier.verify("ya29.access")


def test_should_report_an_answer_that_is_not_json_as_unavailable() -> None:
    def handler(_: httpx2.Request) -> httpx2.Response:
        return httpx2.Response(200, text="<html>")

    verifier = GoogleTokenVerifier(
        _CLIENT_ID, httpx2.Client(transport=httpx2.MockTransport(handler))
    )

    with pytest.raises(OAuthUnavailableError):
        verifier.verify("ya29.access")


def test_should_report_a_malformed_answer_as_unavailable() -> None:
    with pytest.raises(OAuthUnavailableError):
        _verifier(200, {"aud": ["not", "a", "string"]}).verify("ya29.access")
