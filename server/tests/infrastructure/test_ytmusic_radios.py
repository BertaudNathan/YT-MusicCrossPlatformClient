from typing import Any, cast

import pytest
from ytmusicapi.exceptions import YTMusicServerError

from ytmusic_server.domain.catalog import (
    ArtistCredit,
    Artwork,
    CatalogItemNotFound,
    TrackResult,
)
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.domain.radio import MAX_RADIO_TRACKS, Radio
from ytmusic_server.infrastructure.ytmusic_radios import YTMusicRadios

_DAFT = "UCRr1xG_2WIDs18a6cIiCxeA"
_RADIO_ID = "RDEMni3jl65KF37F9JYsJM8DGg"
_NO_CONTENT = YTMusicServerError("No content returned by the server.\nEnsure you have access")


def _raw(**track: object) -> dict[str, object]:
    """Titre tel que `get_watch_playlist` le rend."""
    return {
        "videoId": "4D7u5KF7SP8",
        "title": "Get Lucky",
        "length": "6:10",
        "thumbnail": [
            {"url": "https://yt3.googleusercontent.com/a=w60-h60-l90-rj", "width": 60},
            {"url": "https://yt3.googleusercontent.com/a=w544-h544-l90-rj", "width": 544},
        ],
        "videoType": "MUSIC_VIDEO_TYPE_ATV",
        "artists": [{"name": "Daft Punk", "id": _DAFT}],
        "album": {"name": "Random Access Memories", "id": "MPREb_K8qWMWVqXGi"},
        **track,
    }


class _Client:
    def __init__(self, watch: object, artist: object) -> None:
        self._watch = watch
        self._artist = artist
        self.watched: list[dict[str, object]] = []

    def __enter__(self) -> "_Client":
        return self

    def __exit__(self, *_: object) -> None:
        pass

    def get_artist(self, channelId: str) -> dict[str, Any]:  # noqa: N803 — nom de ytmusicapi
        return cast("dict[str, Any]", _answer(self._artist))

    def get_watch_playlist(self, **asked: object) -> dict[str, Any]:
        self.watched.append(asked)
        return cast("dict[str, Any]", _answer(self._watch))


def _answer(outcome: object) -> object:
    if isinstance(outcome, Exception):
        raise outcome
    return outcome


def _radios(watch: object, artist: object = None) -> tuple[YTMusicRadios, _Client, list[str]]:
    client, languages = _Client(watch, artist), list[str]()

    def open_client(language: str) -> _Client:
        languages.append(language)
        return client

    return YTMusicRadios(open_client), client, languages


def _tracks(*raw: object) -> tuple[TrackResult, ...]:
    outcome = _radios({"tracks": list(raw)})[0].of_track("4D7u5KF7SP8", "fr")
    assert isinstance(outcome, Radio)
    return outcome.tracks


def test_should_ask_for_the_radio_of_a_track_in_the_language_of_the_app() -> None:
    radios, client, languages = _radios({"tracks": [_raw()]})

    radios.of_track("4D7u5KF7SP8", "fr")

    assert client.watched == [
        {"videoId": "4D7u5KF7SP8", "radio": True, "limit": MAX_RADIO_TRACKS},
    ]
    assert languages == ["fr"]


def test_should_read_everything_a_track_shows() -> None:
    assert _tracks(_raw()) == (
        TrackResult(
            video_id="4D7u5KF7SP8",
            title="Get Lucky",
            type="song",
            artists=(ArtistCredit("Daft Punk", _DAFT),),
            album_title="Random Access Memories",
            album_id="MPREb_K8qWMWVqXGi",
            duration_seconds=370,
            artwork=Artwork("https://yt3.googleusercontent.com/a=w1080-h1080-l90-rj"),
        ),
    )


@pytest.mark.parametrize(
    ("length", "seconds"),
    [("0:09", 9), ("1:02:03", 3723), ("", None), ("live", None), (None, None), ("6:99", None)],
)
def test_should_read_the_length_of_a_track(length: object, seconds: int | None) -> None:
    assert _tracks(_raw(length=length))[0].duration_seconds == seconds


def test_should_tell_clips_from_songs() -> None:
    assert _tracks(_raw(videoType="MUSIC_VIDEO_TYPE_OMV", album=None))[0].type == "video"


def test_should_skip_malformed_and_repeated_tracks() -> None:
    tracks = _tracks(
        _raw(), _raw(videoId="../x"), _raw(title=""), "x", _raw(), _raw(videoId="b" * 11)
    )

    assert [track.video_id for track in tracks] == ["4D7u5KF7SP8", "b" * 11]


def test_should_keep_a_bounded_number_of_tracks() -> None:
    raw = [_raw(videoId=f"{i:011d}") for i in range(MAX_RADIO_TRACKS + 10)]

    assert len(_tracks(*raw)) == MAX_RADIO_TRACKS


def test_should_follow_the_radio_of_the_artist_page() -> None:
    radios, client, _ = _radios({"tracks": [_raw()]}, {"radioId": _RADIO_ID})

    outcome = radios.of_artist(_DAFT, "fr")

    assert isinstance(outcome, Radio)
    assert client.watched == [{"playlistId": _RADIO_ID, "limit": MAX_RADIO_TRACKS}]


@pytest.mark.parametrize(
    "artist", [{}, {"radioId": None}, {"radioId": "PLsomething"}, {"radioId": "RD../x"}, KeyError()]
)
def test_should_find_no_radio_for_an_artist_without_one(artist: object) -> None:
    radios, client, _ = _radios({"tracks": [_raw()]}, artist)

    assert radios.of_artist(_DAFT, "fr") == CatalogItemNotFound()
    assert client.watched == []


@pytest.mark.parametrize("watch", [_NO_CONTENT, KeyError(), {"tracks": []}, {"tracks": [{}]}])
def test_should_find_no_radio_for_an_unknown_track(watch: object) -> None:
    assert _radios(watch)[0].of_track("aaaaaaaaaaa", "fr") == CatalogItemNotFound()


@pytest.mark.parametrize("watch", [YTMusicServerError("Server returned HTTP 503"), {}, "x"])
def test_should_report_youtube_music_unavailable(watch: object) -> None:
    with pytest.raises(OAuthUnavailableError):
        _radios(watch)[0].of_track("4D7u5KF7SP8", "fr")
