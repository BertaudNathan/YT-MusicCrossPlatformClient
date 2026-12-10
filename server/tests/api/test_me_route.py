import pytest
from fastapi.testclient import TestClient

from tests.fakes import FakeDirectory
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.account import AccountProfile, NoChannel, TokenRejected


def _get_me(directory: FakeDirectory, headers: dict[str, str] | None = None) -> tuple[int, object]:
    client = TestClient(create_app(account_directory=directory, env={}))
    response = client.get("/v1/me", headers=headers or {"Authorization": "Bearer ya29.access"})
    return response.status_code, response.json()


def _problem(directory: FakeDirectory, headers: dict[str, str] | None = None) -> tuple[int, str]:
    """Statut et `code` de l'erreur RFC 9457 renvoyée."""
    status, body = _get_me(directory, headers)
    assert isinstance(body, dict)
    return status, body["code"]


def test_should_return_the_channel_of_the_signed_in_account() -> None:
    directory = FakeDirectory(AccountProfile(channel_id="UC123", name="Léa"))

    status, body = _get_me(directory)

    assert (status, body) == (200, {"channelId": "UC123", "name": "Léa"})
    assert directory.tokens == ["ya29.access"]


def test_should_answer_401_when_google_rejects_the_token() -> None:
    assert _problem(FakeDirectory(TokenRejected())) == (401, "token_rejected")


def test_should_answer_409_when_the_account_has_no_channel() -> None:
    assert _problem(FakeDirectory(NoChannel())) == (409, "no_channel")


def test_should_answer_502_when_youtube_is_unavailable() -> None:
    assert _problem(FakeDirectory(None)) == (502, "oauth_unavailable")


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

    assert _problem(directory, headers) == (401, "missing_token")
    assert directory.tokens == []
