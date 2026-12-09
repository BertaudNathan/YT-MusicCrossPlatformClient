import pytest
from fastapi.testclient import TestClient

from ytmusic_server.api.main import create_app
from ytmusic_server.domain.account import AccountLookup, AccountProfile, NoChannel, TokenRejected
from ytmusic_server.domain.oauth import OAuthUnavailableError


class FakeDirectory:
    def __init__(self, outcome: AccountLookup | None) -> None:
        self._outcome = outcome
        self.tokens: list[str] = []

    def current(self, access_token: str) -> AccountLookup:
        self.tokens.append(access_token)
        if self._outcome is None:
            raise OAuthUnavailableError("YouTube unreachable")
        return self._outcome


def _get_me(directory: FakeDirectory, headers: dict[str, str] | None = None) -> tuple[int, object]:
    client = TestClient(create_app(account_directory=directory, env={}))
    response = client.get("/v1/me", headers=headers or {"Authorization": "Bearer ya29.access"})
    return response.status_code, response.json()


def test_should_return_the_channel_of_the_signed_in_account() -> None:
    directory = FakeDirectory(AccountProfile(channel_id="UC123", name="Léa"))

    status, body = _get_me(directory)

    assert (status, body) == (200, {"channelId": "UC123", "name": "Léa"})
    assert directory.tokens == ["ya29.access"]


def test_should_answer_401_when_google_rejects_the_token() -> None:
    assert _get_me(FakeDirectory(TokenRejected())) == (401, {"detail": "token_rejected"})


def test_should_answer_409_when_the_account_has_no_channel() -> None:
    assert _get_me(FakeDirectory(NoChannel())) == (409, {"detail": "no_channel"})


def test_should_answer_502_when_youtube_is_unavailable() -> None:
    assert _get_me(FakeDirectory(None)) == (502, {"detail": "oauth_unavailable"})


@pytest.mark.parametrize(
    "headers",
    [
        {"X-Other": "1"},
        {"Authorization": "Basic abc"},
        {"Authorization": "Bearer ya29 <script>"},
    ],
)
def test_should_answer_401_without_calling_google_when_the_token_is_missing_or_malformed(
    headers: dict[str, str],
) -> None:
    directory = FakeDirectory(AccountProfile(channel_id="UC123", name="Léa"))

    status, body = _get_me(directory, headers)

    assert (status, body) == (401, {"detail": "missing_token"})
    assert directory.tokens == []
