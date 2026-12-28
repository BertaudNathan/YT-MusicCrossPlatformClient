import pytest
from fastapi.testclient import TestClient

from tests.fakes import FakeRatings
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import Rated, RatingOutcome

_PATH = "/v1/library/liked-tracks/"


def _send(
    method: str, outcome: RatingOutcome | None, video_id: str = "5NV6Rdv1a3I"
) -> tuple[int, str, FakeRatings]:
    ratings = FakeRatings(outcome)
    client = TestClient(create_app(account_ratings=ratings, env={}))
    response = client.request(method, _PATH + video_id, headers={"Authorization": "Bearer ya29.a"})
    return response.status_code, response.text, ratings


@pytest.mark.parametrize(("method", "liked"), [("PUT", True), ("DELETE", False)])
def test_should_like_or_unlike_the_track(method: str, liked: bool) -> None:
    status, body, ratings = _send(method, Rated())

    assert (status, body) == (204, "")
    assert ratings.asked == [("ya29.a", "5NV6Rdv1a3I", liked)]


@pytest.mark.parametrize(
    ("outcome", "status", "code"),
    [
        (CatalogItemNotFound(), 404, "not_found"),
        (TokenRejected(), 401, "token_rejected"),
        (None, 502, "oauth_unavailable"),
    ],
)
def test_should_describe_a_failure_as_a_problem(
    outcome: RatingOutcome | None, status: int, code: str
) -> None:
    answered, body, _ = _send("PUT", outcome)

    assert answered == status
    assert f'"code":"{code}"' in body


def test_should_refuse_a_malformed_video_id_without_asking_youtube() -> None:
    status, _, ratings = _send("PUT", Rated(), video_id="short")

    assert status == 422
    assert ratings.asked == []
