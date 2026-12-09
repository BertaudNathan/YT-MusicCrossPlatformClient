import logging

import pytest
from fastapi.testclient import TestClient

from ytmusic_server.api.main import create_app
from ytmusic_server.domain.oauth import (
    DeviceAuthorization,
    Granted,
    OAuthUnavailableError,
    PollOutcome,
    PollStatus,
    RefreshOutcome,
    RefreshRejected,
    TokenGrant,
)

AUTHORIZATION = DeviceAuthorization(
    device_code="AH-device",
    user_code="ABCD-EFGH",
    verification_url="https://www.google.com/device",
    expires_in=1800,
    interval=5,
)
GRANT = TokenGrant(access_token="ya29.access", expires_in=3599, refresh_token="1//refresh")


class FakeGateway:
    def __init__(
        self,
        poll: PollOutcome = PollStatus.PENDING,
        refresh: RefreshOutcome = GRANT,
        *,
        unavailable: bool = False,
    ) -> None:
        self._poll = poll
        self._refresh = refresh
        self._unavailable = unavailable
        self.revoked: list[str] = []

    def request_device_code(self) -> DeviceAuthorization:
        self._fail_if_unavailable()
        return AUTHORIZATION

    def poll(self, device_code: str) -> PollOutcome:
        self._fail_if_unavailable()
        return self._poll

    def refresh(self, refresh_token: str) -> RefreshOutcome:
        self._fail_if_unavailable()
        return self._refresh

    def revoke(self, token: str) -> None:
        self._fail_if_unavailable()
        self.revoked.append(token)

    def _fail_if_unavailable(self) -> None:
        if self._unavailable:
            raise OAuthUnavailableError("Google OAuth unreachable")


def _client(gateway: FakeGateway) -> TestClient:
    return TestClient(create_app(oauth_gateway=gateway))


def test_should_return_the_code_to_display_when_sign_in_starts() -> None:
    response = _client(FakeGateway()).post("/v1/auth/device-code")

    assert response.status_code == 200
    assert response.json() == {
        "deviceCode": "AH-device",
        "userCode": "ABCD-EFGH",
        "verificationUrl": "https://www.google.com/device",
        "expiresIn": 1800,
        "interval": 5,
    }


@pytest.mark.parametrize("status", list(PollStatus))
def test_should_relay_the_waiting_status_without_tokens(status: PollStatus) -> None:
    response = _client(FakeGateway(poll=status)).post(
        "/v1/auth/token", json={"deviceCode": "AH-device"}
    )

    assert response.status_code == 200
    assert response.json() == {"status": status.value, "tokens": None}


def test_should_return_the_tokens_once_the_user_has_validated() -> None:
    response = _client(FakeGateway(poll=Granted(GRANT))).post(
        "/v1/auth/token", json={"deviceCode": "AH-device"}
    )

    assert response.status_code == 200
    assert response.json() == {
        "status": "granted",
        "tokens": {"accessToken": "ya29.access", "expiresIn": 3599, "refreshToken": "1//refresh"},
    }


def test_should_return_a_new_access_token_when_refreshing() -> None:
    renewed = TokenGrant(access_token="ya29.new", expires_in=3599)

    response = _client(FakeGateway(refresh=renewed)).post(
        "/v1/auth/refresh", json={"refreshToken": "1//refresh"}
    )

    assert response.status_code == 200
    assert response.json() == {"accessToken": "ya29.new", "expiresIn": 3599, "refreshToken": None}


def test_should_answer_401_when_google_rejects_the_refresh_token() -> None:
    gateway = FakeGateway(refresh=RefreshRejected())

    response = _client(gateway).post("/v1/auth/refresh", json={"refreshToken": "1//revoked"})

    assert response.status_code == 401
    assert response.json() == {"detail": "refresh_rejected"}


@pytest.mark.parametrize(
    ("path", "body"),
    [
        ("/v1/auth/device-code", None),
        ("/v1/auth/token", {"deviceCode": "AH-device"}),
        ("/v1/auth/refresh", {"refreshToken": "1//refresh"}),
        ("/v1/auth/revoke", {"token": "1//refresh"}),
    ],
)
def test_should_answer_502_when_google_is_unavailable(
    path: str, body: dict[str, str] | None
) -> None:
    response = _client(FakeGateway(unavailable=True)).post(path, json=body)

    assert response.status_code == 502
    assert response.json() == {"detail": "oauth_unavailable"}


@pytest.mark.parametrize(
    ("path", "body"),
    [
        ("/v1/auth/device-code", None),
        ("/v1/auth/token", {"deviceCode": "AH-device"}),
        ("/v1/auth/refresh", {"refreshToken": "1//refresh"}),
        ("/v1/auth/revoke", {"token": "1//refresh"}),
    ],
)
def test_should_answer_503_when_no_oauth_client_is_configured(
    path: str, body: dict[str, str] | None
) -> None:
    client = TestClient(create_app(env={}))

    response = client.post(path, json=body)

    assert response.status_code == 503
    assert response.json() == {"detail": "oauth_not_configured"}


@pytest.mark.parametrize(
    ("path", "body"),
    [
        ("/v1/auth/token", {}),
        ("/v1/auth/token", {"deviceCode": ""}),
        ("/v1/auth/token", {"deviceCode": "AH device"}),
        ("/v1/auth/token", {"deviceCode": "A" * 2049}),
        ("/v1/auth/refresh", {"refreshToken": "1//<script>"}),
        ("/v1/auth/revoke", {}),
        ("/v1/auth/revoke", {"token": "1// space"}),
    ],
)
def test_should_reject_malformed_input(path: str, body: dict[str, str]) -> None:
    response = _client(FakeGateway()).post(path, json=body)

    assert response.status_code == 422


def test_should_never_log_tokens(caplog: pytest.LogCaptureFixture) -> None:
    caplog.set_level(logging.DEBUG)

    _client(FakeGateway(poll=Granted(GRANT))).post(
        "/v1/auth/token", json={"deviceCode": "AH-device"}
    )

    assert "ya29.access" not in caplog.text
    assert "1//refresh" not in caplog.text


def test_should_enable_the_relay_when_the_oauth_client_is_configured() -> None:
    env = {"YTM_OAUTH_CLIENT_ID": "client-id", "YTM_OAUTH_CLIENT_SECRET": "client-secret"}

    app = create_app(env=env)

    assert app.state.oauth_relay is not None


def test_should_revoke_the_token_and_answer_204() -> None:
    gateway = FakeGateway()

    response = _client(gateway).post("/v1/auth/revoke", json={"token": "1//refresh"})

    assert response.status_code == 204
    assert response.content == b""
    assert gateway.revoked == ["1//refresh"]


def test_should_never_log_the_revoked_token(caplog: pytest.LogCaptureFixture) -> None:
    caplog.set_level(logging.DEBUG)

    _client(FakeGateway()).post("/v1/auth/revoke", json={"token": "1//refresh"})

    assert "1//refresh" not in caplog.text
