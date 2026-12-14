import httpx2
import pytest

from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.youtube_data_pages import (
    DataModel,
    MissingError,
    PageReader,
    RejectedError,
)


class _Named(DataModel):
    name: str


def _reader(status: int, pages: list[object]) -> PageReader:
    def handle(request: httpx2.Request) -> httpx2.Response:
        token = request.url.params.get("pageToken")
        return httpx2.Response(status, json=pages[int(token) if token else 0])

    return PageReader(httpx2.Client(transport=httpx2.MockTransport(handle)))


def test_should_read_the_valid_items_of_every_page() -> None:
    reader = _reader(
        200,
        [{"items": [{"name": "a"}, {"bad": 1}], "nextPageToken": "1"}, {"items": [{"name": "b"}]}],
    )

    items = reader.valid_items("things", {}, "ya29.a", _Named, max_pages=5)

    assert [item.name for item in items] == ["a", "b"]


def test_should_report_a_missing_resource_as_a_failure_of_its_own() -> None:
    reader = _reader(404, [{"error": {"errors": [{"reason": "playlistNotFound"}]}}])

    with pytest.raises(MissingError) as error:
        reader.valid_items("playlistItems", {}, "ya29.a", _Named, max_pages=1)

    assert isinstance(error.value, OAuthUnavailableError)
    assert "ya29" not in str(error.value)


def test_should_stop_on_a_rejected_token() -> None:
    reader = _reader(401, [{}])

    with pytest.raises(RejectedError):
        reader.valid_items("things", {}, "ya29.a", _Named, max_pages=1)
