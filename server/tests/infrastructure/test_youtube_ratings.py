import httpx2
import pytest

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import Rated
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.youtube_ratings import YouTubeRatings


class _Google:
    """Faux Google : répond `status` (et `body`) à chaque requête, et les note."""

    def __init__(self, status: int = 204, body: object = None) -> None:
        self._status = status
        self._body = body
        self.sent: list[httpx2.Request] = []

    def handle(self, request: httpx2.Request) -> httpx2.Response:
        self.sent.append(request)
        if self._body is None:
            return httpx2.Response(self._status)
        return httpx2.Response(self._status, json=self._body)

    def ratings(self) -> YouTubeRatings:
        return YouTubeRatings(httpx2.Client(transport=httpx2.MockTransport(self.handle)))


@pytest.mark.parametrize(("liked", "rating"), [(True, "like"), (False, "none")])
def test_should_rate_the_video_for_the_token_owner(liked: bool, rating: str) -> None:
    google = _Google()

    outcome = google.ratings().rate("ya29.access", "5NV6Rdv1a3I", liked=liked)

    assert outcome == Rated()
    (request,) = google.sent
    assert request.method == "POST"
    assert request.url.path == "/youtube/v3/videos/rate"
    assert dict(request.url.params) == {"id": "5NV6Rdv1a3I", "rating": rating}
    assert request.headers["authorization"] == "Bearer ya29.access"


def test_should_report_a_rejected_token() -> None:
    assert _Google(401).ratings().rate("ya29.x", "5NV6Rdv1a3I", liked=True) == TokenRejected()


def test_should_not_find_a_video_youtube_does_not_know() -> None:
    google = _Google(404, {"error": {"errors": [{"reason": "videoNotFound"}]}})

    assert google.ratings().rate("ya29.x", "5NV6Rdv1a3I", liked=True) == CatalogItemNotFound()


@pytest.mark.parametrize(
    ("status", "body"),
    [(403, {"error": {"errors": [{"reason": "quotaExceeded"}]}}), (500, None)],
)
def test_should_fail_technically_when_youtube_refuses_for_now(status: int, body: object) -> None:
    google = _Google(status, body)

    with pytest.raises(OAuthUnavailableError) as error:
        google.ratings().rate("ya29.access", "5NV6Rdv1a3I", liked=True)

    assert "ya29" not in str(error.value)


def test_should_name_the_google_reason() -> None:
    google = _Google(403, {"error": {"errors": [{"reason": "quotaExceeded"}]}})

    with pytest.raises(OAuthUnavailableError, match="quotaExceeded"):
        google.ratings().rate("ya29.access", "5NV6Rdv1a3I", liked=True)


def test_should_fail_technically_when_youtube_is_unreachable() -> None:
    def handler(request: httpx2.Request) -> httpx2.Response:
        raise httpx2.ConnectError("unreachable", request=request)

    ratings = YouTubeRatings(httpx2.Client(transport=httpx2.MockTransport(handler)))

    with pytest.raises(OAuthUnavailableError):
        ratings.rate("ya29.access", "5NV6Rdv1a3I", liked=True)


def test_should_fail_technically_on_a_body_that_is_not_json() -> None:
    def handler(request: httpx2.Request) -> httpx2.Response:
        return httpx2.Response(500, content=b"<html>oops</html>")

    ratings = YouTubeRatings(httpx2.Client(transport=httpx2.MockTransport(handler)))

    with pytest.raises(OAuthUnavailableError, match="HTTP 500"):
        ratings.rate("ya29.access", "5NV6Rdv1a3I", liked=True)
