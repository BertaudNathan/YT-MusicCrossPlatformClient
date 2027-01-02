from typing import Any, cast

import pytest
from ytmusicapi.exceptions import YTMusicServerError
from ytmusicapi.models.lyrics import LyricLine

from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.lyrics import Lyrics, LyricsLine, Song, TrackLyrics
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.ytmusic_lyrics import YTMusicLyrics

_VIDEO = "4D7u5KF7SP8"
_LYRICS_ID = "MPLYt_K8qWMWVqXGi-8"
_UPLOAD = "MUSIC_VIDEO_TYPE_UGC"
_TRACK = {
    "videoId": _VIDEO,
    "title": "Some Song",
    "artists": [{"name": "Jane Doe", "id": None}],
    "length": "4:40",
    "videoType": "MUSIC_VIDEO_TYPE_ATV",
}
_SONG = Song("Some Song", "Jane Doe", 280)
_WATCH = {"tracks": [_TRACK], "lyrics": _LYRICS_ID}
_NO_CONTENT = YTMusicServerError("No content returned by the server.\nEnsure you have access")
_DOWN = YTMusicServerError("Server returned HTTP 503")
# Paroles inventées : aucune œuvre n'entre dans le dépôt.
_TIMED = {
    "lyrics": [LyricLine("First  made-up line\n", 0, 900, 1), LyricLine("Second", 950, 1800, 2)],
    "source": "Source : Exemple",
    "hasTimestamps": True,
}
_FLAT = {"lyrics": "First\nSecond", "source": "Source : Exemple", "hasTimestamps": False}
_VERSES = {"lyrics": "First\r\n\r\n\r\nSecond\r\n", "source": None, "hasTimestamps": False}


class _Client:
    def __init__(self, watch: object, mobile: object, text: object) -> None:
        self._watch, self._mobile, self._text = watch, mobile, text
        self.asked: list[tuple[str, bool]] = []

    def __enter__(self) -> "_Client":
        return self

    def __exit__(self, *_: object) -> None:
        pass

    def get_watch_playlist(self, *, videoId: str, limit: int) -> dict[str, Any]:  # noqa: N803
        assert (videoId, limit) == (_VIDEO, 1)
        return cast("dict[str, Any]", _answer(self._watch))

    def get_lyrics(self, browseId: str, timestamps: bool) -> Any:  # noqa: ANN401, N803
        self.asked.append((browseId, timestamps))
        return _answer(self._mobile if timestamps else self._text)


def _answer(outcome: object) -> object:
    if isinstance(outcome, Exception):
        raise outcome
    return outcome


def _ask(
    watch: object = _WATCH, mobile: object = _TIMED, text: object = None
) -> tuple[object, _Client, list[str]]:
    client, languages = _Client(watch, mobile, text), list[str]()

    def open_client(language: str) -> _Client:
        languages.append(language)
        return client

    return YTMusicLyrics(open_client).of_track(_VIDEO, "fr"), client, languages


def _lyrics_of(outcome: object) -> Lyrics:
    assert isinstance(outcome, TrackLyrics)
    assert outcome.lyrics is not None
    return outcome.lyrics


def test_should_read_timed_lyrics_in_one_request() -> None:
    outcome, client, languages = _ask()

    assert outcome == TrackLyrics(
        Lyrics(
            (LyricsLine("First made-up line", 0), LyricsLine("Second", 950)), "Source : Exemple"
        ),
        _SONG,
    )
    assert client.asked == [(_LYRICS_ID, True)]
    assert languages == ["fr"]


def test_should_read_the_verses_of_lyrics_without_times() -> None:
    outcome, client, _ = _ask(mobile=_FLAT, text=_VERSES)

    assert outcome == TrackLyrics(
        Lyrics((LyricsLine("First"), LyricsLine(""), LyricsLine("Second")), "Source : Exemple"),
        _SONG,
    )
    assert client.asked == [(_LYRICS_ID, True), (_LYRICS_ID, False)]


@pytest.mark.parametrize("text", [None, _DOWN, KeyError(), "x", {"lyrics": ""}])
def test_should_do_without_the_verses_when_they_are_missing(text: object) -> None:
    outcome, _, _ = _ask(mobile=_FLAT, text=text)

    assert outcome == TrackLyrics(
        Lyrics((LyricsLine("First"), LyricsLine("Second")), "Source : Exemple"), _SONG
    )


@pytest.mark.parametrize("watch", [_NO_CONTENT, KeyError()])
def test_should_not_find_an_unknown_track(watch: object) -> None:
    assert _ask(watch=watch)[0] == CatalogItemNotFound()


@pytest.mark.parametrize("lyrics_id", [None, "../x"])
def test_should_name_the_song_that_has_no_lyrics(lyrics_id: object) -> None:
    outcome, client, _ = _ask(watch={"tracks": [_TRACK], "lyrics": lyrics_id})

    assert outcome == TrackLyrics(None, Song("Some Song", "Jane Doe", 280))
    assert client.asked == []


@pytest.mark.parametrize(
    ("changes", "song"),
    [
        (
            {"title": "Jane Doe - Some Song (Official Video)", "videoType": _UPLOAD},
            Song("Some Song", "Jane Doe", 280),
        ),
        ({"title": "Some Song [Lyrics]", "videoType": _UPLOAD}, Song("Some Song", "Jane Doe", 280)),
        ({"title": "One - Two"}, Song("One - Two", "Jane Doe", 280)),
    ],
)
def test_should_read_the_song_named_by_a_video(changes: dict[str, object], song: Song) -> None:
    assert _ask(watch={"tracks": [{**_TRACK, **changes}]})[0] == TrackLyrics(None, song)


@pytest.mark.parametrize(
    "tracks",
    [
        None,
        [],
        ["x"],
        [{**_TRACK, "title": ""}],
        [{**_TRACK, "artists": []}],
        [{**_TRACK, "length": None}],
        [{**_TRACK, "videoId": "a" * 11}],
    ],
)
def test_should_name_no_song_it_cannot_read(tracks: object) -> None:
    assert _ask(watch={"tracks": tracks, "lyrics": None})[0] == TrackLyrics(None, None)


@pytest.mark.parametrize("mobile", [None, {"lyrics": ""}, {"lyrics": [LyricLine("♪", 0, 9, 1)]}])
def test_should_find_no_lyrics_without_a_word(mobile: object) -> None:
    assert _ask(mobile=mobile)[0] == TrackLyrics(None, _SONG)


@pytest.mark.parametrize("source", [None, "", 3, "x" * 501])
def test_should_forget_an_unreadable_source(source: object) -> None:
    outcome, _, _ = _ask(mobile={**_TIMED, "source": source})

    lyrics = _lyrics_of(outcome)
    assert lyrics.source is None


def test_should_forget_times_that_make_no_sense() -> None:
    lines = [LyricLine("First", 900, 950, 1), LyricLine("Second", 10, 1800, 2)]

    outcome, _, _ = _ask(mobile={**_TIMED, "lyrics": lines})

    lyrics = _lyrics_of(outcome)
    assert lyrics.lines == (LyricsLine("First"), LyricsLine("Second"))


@pytest.mark.parametrize(
    ("watch", "mobile"),
    [(_DOWN, None), ("x", None), (_WATCH, _DOWN), (_WATCH, KeyError()), (_WATCH, "x")],
)
def test_should_report_youtube_music_unavailable(watch: object, mobile: object) -> None:
    with pytest.raises(OAuthUnavailableError):
        _ask(watch=watch, mobile=mobile)
