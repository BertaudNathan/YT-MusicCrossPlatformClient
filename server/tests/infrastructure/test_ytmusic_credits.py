from typing import Any

import pytest
from ytmusicapi.exceptions import YTMusicServerError

from ytmusic_server.domain.catalog import ArtistCredit
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.domain.track_credits import TrackCredits
from ytmusic_server.infrastructure.ytmusic_credits import YTMusicCredits

_DAFT = {"name": "Daft Punk", "id": "UCRr1xG_2WIDs18a6cIiCxeA"}
_RAM = {"name": "Random Access Memories", "id": "MPREb_K8qWMWVqXGi"}


class _Client:
    def __init__(self, outcome: object) -> None:
        self._outcome = outcome
        self.asked: list[tuple[str, int]] = []
        self.languages: list[str] = []

    def __enter__(self) -> "_Client":
        return self

    def __exit__(self, *_: object) -> None:
        pass

    def get_watch_playlist(self, videoId: str, limit: int) -> dict[str, Any]:  # noqa: N803
        self.asked.append((videoId, limit))
        if isinstance(self._outcome, Exception):
            raise self._outcome
        assert isinstance(self._outcome, dict)
        return self._outcome


def _credits(outcome: object, video_id: str = "4D7u5KF7SP8") -> TrackCredits:
    client = _Client(outcome)

    def open_client(language: str) -> _Client:
        client.languages.append(language)
        return client

    return YTMusicCredits(open_client).credits(video_id)


def _watch(**track: object) -> dict[str, Any]:
    return {"tracks": [{"videoId": "4D7u5KF7SP8", "title": "Get Lucky", **track}]}


def test_should_read_the_artists_and_album_of_a_track() -> None:
    credited = _credits(_watch(artists=[_DAFT], album=_RAM))

    assert credited == TrackCredits(
        artists=(ArtistCredit("Daft Punk", "UCRr1xG_2WIDs18a6cIiCxeA"),),
        album_title="Random Access Memories",
        album_id="MPREb_K8qWMWVqXGi",
    )


def test_should_ask_for_the_track_alone_in_english() -> None:
    client = _Client(_watch(artists=[_DAFT]))
    languages: list[str] = []

    def open_client(language: str) -> _Client:
        languages.append(language)
        return client

    YTMusicCredits(open_client).credits("4D7u5KF7SP8")

    assert client.asked == [("4D7u5KF7SP8", 1)]
    assert languages == ["en"]


def test_should_give_a_clip_its_artists_without_album() -> None:
    assert _credits(_watch(artists=[_DAFT], album=None)) == TrackCredits(
        artists=(ArtistCredit("Daft Punk", "UCRr1xG_2WIDs18a6cIiCxeA"),),
    )


def test_should_forget_malformed_ids_and_keep_the_names() -> None:
    credited = _credits(
        _watch(artists=[{"name": "Daft Punk", "id": "../x"}], album={"name": "RAM", "id": "x"})
    )

    assert credited == TrackCredits(
        artists=(ArtistCredit("Daft Punk"),), album_title="RAM", album_id=None
    )


@pytest.mark.parametrize(
    "raw",
    [
        {},
        {"tracks": []},
        {"tracks": "x"},
        {"tracks": [{"videoId": "otherVideo1", "artists": [_DAFT]}]},
        {"tracks": [{"videoId": "4D7u5KF7SP8", "artists": "x"}]},
    ],
)
def test_should_give_nothing_for_an_unknown_answer(raw: dict[str, Any]) -> None:
    assert _credits(raw) == TrackCredits()


def test_should_report_youtube_music_unavailable() -> None:
    with pytest.raises(OAuthUnavailableError):
        _credits(YTMusicServerError("Server returned HTTP 503"))
