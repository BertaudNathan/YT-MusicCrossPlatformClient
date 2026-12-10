from ytmusic_server.application.oauth_relay import (
    PollDeviceSignIn,
    RefreshAccessToken,
    RevokeToken,
    StartDeviceSignIn,
)
from ytmusic_server.domain.oauth import (
    DeviceAuthorization,
    Granted,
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
    def __init__(self, poll: PollOutcome, refresh: RefreshOutcome) -> None:
        self._poll = poll
        self._refresh = refresh
        self.polled: list[str] = []
        self.refreshed: list[str] = []
        self.revoked: list[str] = []

    def request_device_code(self) -> DeviceAuthorization:
        return AUTHORIZATION

    def poll(self, device_code: str) -> PollOutcome:
        self.polled.append(device_code)
        return self._poll

    def refresh(self, refresh_token: str) -> RefreshOutcome:
        self.refreshed.append(refresh_token)
        return self._refresh

    def revoke(self, token: str) -> None:
        self.revoked.append(token)


def test_should_return_the_device_authorization_when_sign_in_starts() -> None:
    use_case = StartDeviceSignIn(FakeGateway(PollStatus.PENDING, GRANT))

    assert use_case() == AUTHORIZATION


def test_should_poll_google_with_the_device_code() -> None:
    gateway = FakeGateway(Granted(GRANT), GRANT)

    outcome = PollDeviceSignIn(gateway)("AH-device")

    assert outcome == Granted(GRANT)
    assert gateway.polled == ["AH-device"]


def test_should_relay_a_pending_status_while_the_user_has_not_validated() -> None:
    outcome = PollDeviceSignIn(FakeGateway(PollStatus.PENDING, GRANT))("AH-device")

    assert outcome is PollStatus.PENDING


def test_should_refresh_the_access_token_with_the_refresh_token() -> None:
    gateway = FakeGateway(PollStatus.PENDING, GRANT)

    outcome = RefreshAccessToken(gateway)("1//refresh")

    assert outcome == GRANT
    assert gateway.refreshed == ["1//refresh"]


def test_should_relay_a_rejection_when_google_refuses_the_refresh_token() -> None:
    gateway = FakeGateway(PollStatus.PENDING, RefreshRejected())

    assert RefreshAccessToken(gateway)("1//revoked") == RefreshRejected()


def test_should_revoke_the_token_at_sign_out() -> None:
    gateway = FakeGateway(PollStatus.PENDING, GRANT)

    RevokeToken(gateway)("1//refresh")

    assert gateway.revoked == ["1//refresh"]
