from collections.abc import Callable
from urllib.parse import parse_qs

import httpx2
import pytest

from ytmusic_server.domain.oauth import (
    DeviceAuthorization,
    Granted,
    OAuthUnavailableError,
    PollStatus,
    RefreshRejected,
    TokenGrant,
)
from ytmusic_server.infrastructure.google_oauth_gateway import (
    GoogleOAuthGateway,
    OAuthClientCredentials,
)

CREDENTIALS = OAuthClientCredentials(client_id="client-id", client_secret="client-secret")
TOKENS = {"access_token": "ya29.access", "expires_in": 3599, "refresh_token": "1//refresh"}

type Handler = Callable[[httpx2.Request], httpx2.Response]


def _gateway(handler: Handler) -> GoogleOAuthGateway:
    return GoogleOAuthGateway(CREDENTIALS, httpx2.Client(transport=httpx2.MockTransport(handler)))


def _replying(status: int, payload: object) -> tuple[GoogleOAuthGateway, list[httpx2.Request]]:
    sent: list[httpx2.Request] = []

    def handler(request: httpx2.Request) -> httpx2.Response:
        sent.append(request)
        return httpx2.Response(status, json=payload)

    return _gateway(handler), sent


def _form(request: httpx2.Request) -> dict[str, str]:
    return {key: values[0] for key, values in parse_qs(request.content.decode()).items()}


def test_should_request_a_device_code_for_the_youtube_scope_only() -> None:
    gateway, sent = _replying(
        200,
        {
            "device_code": "AH-device",
            "user_code": "ABCD-EFGH",
            "verification_url": "https://www.google.com/device",
            "expires_in": 1800,
            "interval": 5,
        },
    )

    authorization = gateway.request_device_code()

    assert authorization == DeviceAuthorization(
        "AH-device", "ABCD-EFGH", "https://www.google.com/device", 1800, 5
    )
    assert str(sent[0].url) == "https://oauth2.googleapis.com/device/code"
    assert _form(sent[0]) == {
        "client_id": "client-id",
        "scope": "https://www.googleapis.com/auth/youtube",
    }


def test_should_exchange_the_device_code_with_the_client_secret() -> None:
    gateway, sent = _replying(200, TOKENS)

    outcome = gateway.poll("AH-device")

    assert outcome == Granted(TokenGrant("ya29.access", 3599, "1//refresh"))
    assert str(sent[0].url) == "https://oauth2.googleapis.com/token"
    assert _form(sent[0]) == {
        "client_id": "client-id",
        "client_secret": "client-secret",
        "device_code": "AH-device",
        "grant_type": "urn:ietf:params:oauth:grant-type:device_code",
    }


@pytest.mark.parametrize(
    ("status", "error", "expected"),
    [
        (428, "authorization_pending", PollStatus.PENDING),
        (403, "slow_down", PollStatus.SLOW_DOWN),
        (403, "access_denied", PollStatus.DENIED),
        (400, "expired_token", PollStatus.EXPIRED),
    ],
)
def test_should_translate_google_waiting_answers(
    status: int, error: str, expected: PollStatus
) -> None:
    gateway, _ = _replying(status, {"error": error})

    assert gateway.poll("AH-device") is expected


def test_should_refresh_with_the_client_secret() -> None:
    gateway, sent = _replying(200, {"access_token": "ya29.new", "expires_in": 3599})

    outcome = gateway.refresh("1//refresh")

    assert outcome == TokenGrant("ya29.new", 3599, None)
    assert _form(sent[0]) == {
        "client_id": "client-id",
        "client_secret": "client-secret",
        "refresh_token": "1//refresh",
        "grant_type": "refresh_token",
    }


def test_should_report_a_rejection_when_the_refresh_token_is_revoked() -> None:
    gateway, _ = _replying(400, {"error": "invalid_grant"})

    assert gateway.refresh("1//revoked") == RefreshRejected()


@pytest.mark.parametrize(
    ("status", "payload"),
    [
        (400, {"error": "invalid_client"}),
        (500, {"error": "internal_failure"}),
        (200, {"access_token": "ya29.access"}),
        (200, ["not", "an", "object"]),
        (502, ["not", "an", "error", "object"]),
    ],
)
def test_should_fail_technically_when_google_answers_unexpectedly(
    status: int, payload: object
) -> None:
    gateway, _ = _replying(status, payload)

    with pytest.raises(OAuthUnavailableError):
        gateway.poll("AH-device")
    with pytest.raises(OAuthUnavailableError):
        gateway.refresh("1//refresh")


def test_should_fail_technically_when_the_device_code_answer_is_an_error() -> None:
    gateway, _ = _replying(401, {"error": "invalid_client"})

    with pytest.raises(OAuthUnavailableError):
        gateway.request_device_code()


def test_should_fail_technically_when_google_is_unreachable() -> None:
    def handler(request: httpx2.Request) -> httpx2.Response:
        raise httpx2.ConnectError("unreachable", request=request)

    with pytest.raises(OAuthUnavailableError):
        _gateway(handler).request_device_code()


def test_should_fail_technically_when_google_answers_with_invalid_json() -> None:
    gateway = _gateway(lambda request: httpx2.Response(200, content=b"<html>"))

    with pytest.raises(OAuthUnavailableError):
        gateway.request_device_code()


def test_should_never_reveal_tokens_in_the_error_message() -> None:
    gateway, _ = _replying(500, {"error": "boom", "refresh_token": "1//leak"})

    with pytest.raises(OAuthUnavailableError) as error:
        gateway.refresh("1//refresh")

    assert "1//" not in str(error.value)


def test_should_hide_the_client_secret_when_credentials_are_printed() -> None:
    assert "client-secret" not in repr(CREDENTIALS)


def test_should_read_credentials_from_the_environment() -> None:
    env = {"YTM_OAUTH_CLIENT_ID": " client-id ", "YTM_OAUTH_CLIENT_SECRET": "client-secret"}

    assert OAuthClientCredentials.from_env(env) == CREDENTIALS


@pytest.mark.parametrize(
    "env",
    [
        {},
        {"YTM_OAUTH_CLIENT_ID": "client-id"},
        {"YTM_OAUTH_CLIENT_ID": "  ", "YTM_OAUTH_CLIENT_SECRET": "client-secret"},
    ],
)
def test_should_have_no_credentials_when_the_environment_is_incomplete(env: dict[str, str]) -> None:
    assert OAuthClientCredentials.from_env(env) is None


def test_should_revoke_the_token_at_google_without_the_client_secret() -> None:
    sent: list[httpx2.Request] = []

    def handler(request: httpx2.Request) -> httpx2.Response:
        sent.append(request)
        return httpx2.Response(200)

    _gateway(handler).revoke("1//refresh")

    assert str(sent[0].url) == "https://oauth2.googleapis.com/revoke"
    assert _form(sent[0]) == {"token": "1//refresh"}


def test_should_accept_a_token_that_google_no_longer_knows() -> None:
    gateway, _ = _replying(400, {"error": "invalid_token"})

    gateway.revoke("1//already-revoked")


@pytest.mark.parametrize(
    ("status", "payload"), [(500, {"error": "backend_error"}), (400, {"error": "invalid_request"})]
)
def test_should_fail_technically_when_the_revocation_fails(
    status: int, payload: dict[str, str]
) -> None:
    gateway, _ = _replying(status, payload)

    with pytest.raises(OAuthUnavailableError) as error:
        gateway.revoke("1//refresh")

    assert "1//" not in str(error.value)


def test_should_fail_technically_when_the_revocation_cannot_reach_google() -> None:
    def handler(request: httpx2.Request) -> httpx2.Response:
        raise httpx2.ConnectError("unreachable", request=request)

    with pytest.raises(OAuthUnavailableError):
        _gateway(handler).revoke("1//refresh")
