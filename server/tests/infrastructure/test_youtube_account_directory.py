import httpx2
import pytest

from ytmusic_server.domain.account import AccountProfile, NoChannel, TokenRejected
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.youtube_account_directory import YouTubeAccountDirectory


def _directory(
    status: int, payload: object, sent: list[httpx2.Request] | None = None
) -> YouTubeAccountDirectory:
    def handler(request: httpx2.Request) -> httpx2.Response:
        if sent is not None:
            sent.append(request)
        return httpx2.Response(status, json=payload)

    return YouTubeAccountDirectory(httpx2.Client(transport=httpx2.MockTransport(handler)))


def test_should_ask_youtube_for_the_channel_of_the_token_owner() -> None:
    sent: list[httpx2.Request] = []
    payload = {"items": [{"id": "UCuAXFkgsw1L7xaCfnd5JJOw", "snippet": {"title": "Léa"}}]}

    profile = _directory(200, payload, sent).current("ya29.access")

    assert profile == AccountProfile(channel_id="UCuAXFkgsw1L7xaCfnd5JJOw", name="Léa")
    assert sent[0].url.path == "/youtube/v3/channels"
    assert dict(sent[0].url.params) == {"part": "snippet", "mine": "true"}
    assert sent[0].headers["authorization"] == "Bearer ya29.access"


def test_should_report_no_channel_when_the_account_has_none() -> None:
    assert _directory(200, {"items": []}).current("ya29.access") == NoChannel()


def test_should_report_a_rejected_token_when_google_answers_401() -> None:
    assert _directory(401, {"error": {"code": 401}}).current("ya29.expired") == TokenRejected()


@pytest.mark.parametrize(
    ("status", "payload"),
    [
        (403, {"error": {"errors": [{"reason": "accessNotConfigured"}]}}),
        (500, {}),
        (200, {"items": [{"id": "UCuAXFkgsw1L7xaCfnd5JJOw"}]}),
    ],
)
def test_should_fail_technically_when_youtube_answers_unexpectedly(
    status: int, payload: object
) -> None:
    with pytest.raises(OAuthUnavailableError):
        _directory(status, payload).current("ya29.access")


def test_should_name_the_google_reason_without_the_token() -> None:
    payload = {"error": {"errors": [{"reason": "accessNotConfigured"}]}}

    with pytest.raises(OAuthUnavailableError) as error:
        _directory(403, payload).current("ya29.access")

    assert "accessNotConfigured" in str(error.value)
    assert "ya29" not in str(error.value)


def test_should_fail_technically_when_youtube_is_unreachable() -> None:
    def handler(request: httpx2.Request) -> httpx2.Response:
        raise httpx2.ConnectError("unreachable", request=request)

    directory = YouTubeAccountDirectory(httpx2.Client(transport=httpx2.MockTransport(handler)))

    with pytest.raises(OAuthUnavailableError):
        directory.current("ya29.access")


def test_should_hide_personal_data_when_a_profile_is_printed() -> None:
    profile = AccountProfile(channel_id="UCuAXFkgsw1L7xaCfnd5JJOw", name="Léa")

    assert "UCuAXFkgsw1L7xaCfnd5JJOw" not in repr(profile)
    assert "Léa" not in repr(profile)


def test_should_fail_technically_when_youtube_answers_with_invalid_json() -> None:
    def handler(request: httpx2.Request) -> httpx2.Response:
        return httpx2.Response(200, content=b"<html>")

    directory = YouTubeAccountDirectory(httpx2.Client(transport=httpx2.MockTransport(handler)))

    with pytest.raises(OAuthUnavailableError):
        directory.current("ya29.access")
