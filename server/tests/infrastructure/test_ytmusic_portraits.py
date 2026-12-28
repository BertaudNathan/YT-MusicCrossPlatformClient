from typing import Any

import pytest
from ytmusicapi.exceptions import YTMusicServerError

from ytmusic_server.domain.catalog import Artwork
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.ytmusic_portraits import YTMusicPortraits

_DAFT_ID = "UCRr1xG_2WIDs18a6cIiCxeA"


class _Client:
    def __init__(self, outcome: object) -> None:
        self._outcome = outcome
        self.asked: list[str] = []
        self.languages: list[str] = []

    def __enter__(self) -> "_Client":
        return self

    def __exit__(self, *_: object) -> None:
        pass

    def get_artist(self, channelId: str) -> dict[str, Any]:  # noqa: N803
        self.asked.append(channelId)
        if isinstance(self._outcome, Exception):
            raise self._outcome
        assert isinstance(self._outcome, dict)
        return self._outcome


def _portrait(outcome: object) -> tuple[Artwork | None, _Client]:
    client = _Client(outcome)

    def open_client(language: str) -> _Client:
        client.languages.append(language)
        return client

    return YTMusicPortraits(open_client).portrait(_DAFT_ID), client


def test_should_read_the_largest_portrait_of_an_artist_in_english() -> None:
    portrait, client = _portrait(
        {
            "name": "Daft Punk",
            "thumbnails": [
                {"url": "https://lh3.googleusercontent.com/daft=w60-h60", "width": 60},
                {"url": "https://lh3.googleusercontent.com/daft=w540-h540", "width": 540},
            ],
        }
    )

    assert portrait == Artwork.of("https://lh3.googleusercontent.com/daft=w1080-h1080")
    assert (client.asked, client.languages) == ([_DAFT_ID], ["en"])


@pytest.mark.parametrize(
    "raw",
    [
        {"name": "Daft Punk"},
        {"name": "Daft Punk", "thumbnails": "oops"},
        {"name": "Daft Punk", "thumbnails": [{"url": "http://evil.example/a", "width": 9}]},
        {"thumbnails": []},
    ],
)
def test_should_have_no_portrait_from_an_unexpected_page(raw: dict[str, Any]) -> None:
    assert _portrait(raw)[0] is None


def test_should_have_no_portrait_for_an_unknown_artist() -> None:
    assert _portrait(KeyError("contents"))[0] is None


def test_should_say_youtube_music_is_unavailable() -> None:
    with pytest.raises(OAuthUnavailableError):
        _portrait(YTMusicServerError("down"))
