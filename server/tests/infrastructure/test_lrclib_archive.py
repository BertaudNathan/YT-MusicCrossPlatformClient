import httpx2
import pytest

from ytmusic_server.domain.lyrics import Lyrics, LyricsLine, Song
from ytmusic_server.infrastructure.lrclib_archive import LRCLIB_SEARCH_URL, LrclibArchive

_SONG = Song("Some Song", "Jane Doe", 280)
# Paroles inventées : aucune œuvre n'entre dans le dépôt.
_PLAIN = "First\n\nSecond"
_SYNCED = "[ar: Jane]\n[00:01.50] First\n[00:04.25]\n[01:02.003] Second"
_TIMED = (LyricsLine("First", 1500), LyricsLine("", 4250), LyricsLine("Second", 62003))


def _record(**changes: object) -> dict[str, object]:
    return {
        "trackName": "Some Song",
        "artistName": "Jane Doe",
        "duration": 279.3,
        "plainLyrics": _PLAIN,
        "syncedLyrics": None,
        **changes,
    }


def _find(
    *records: object, song: Song = _SONG, language: str = "en", status: int = 200
) -> tuple[Lyrics | None, list[httpx2.Request]]:
    sent: list[httpx2.Request] = []

    def handler(request: httpx2.Request) -> httpx2.Response:
        sent.append(request)
        return httpx2.Response(status, json=list(records))

    http = httpx2.Client(transport=httpx2.MockTransport(handler))
    return LrclibArchive(http).find(song, language), sent


def test_should_ask_for_the_title_and_artist_only() -> None:
    lyrics, sent = _find(_record(), song=Song("Some Song (avec John)", "Jane Doe", 280))

    assert lyrics is not None
    assert str(sent[0].url).startswith(LRCLIB_SEARCH_URL)
    assert dict(sent[0].url.params) == {"track_name": "Some Song", "artist_name": "Jane Doe"}
    assert sent[0].headers["User-Agent"] == "lyrics-client/1.0"


@pytest.mark.parametrize(
    ("language", "source"), [("en", "Source: LRCLIB"), ("fr", "Source\xa0: LRCLIB")]
)
def test_should_read_lyrics_and_name_their_source(language: str, source: str) -> None:
    lyrics, _ = _find(_record(), language=language)

    assert lyrics == Lyrics((LyricsLine("First"), LyricsLine(""), LyricsLine("Second")), source)


def test_should_prefer_timed_lyrics_then_the_closest_duration() -> None:
    lyrics, _ = _find(
        _record(duration=280),
        _record(duration=278, syncedLyrics="[00:01.00] Other"),
        _record(duration=279.5, syncedLyrics=_SYNCED),
    )

    assert lyrics is not None
    assert lyrics.lines == _TIMED


def test_should_fall_back_to_the_plain_text_when_times_are_unreadable() -> None:
    lyrics, _ = _find(_record(syncedLyrics="no time here"))

    assert lyrics is not None
    assert lyrics.lines[0] == LyricsLine("First")


@pytest.mark.parametrize(
    "changes",
    [
        {"trackName": "SOME song (feat. John)"},
        {"trackName": "Some Song ft. John"},
        {"artistName": "Jane Doe feat. John"},
        {"duration": 283},
    ],
)
def test_should_recognize_the_same_song(changes: dict[str, object]) -> None:
    assert _find(_record(**changes))[0] is not None


@pytest.mark.parametrize(
    "changes",
    [
        {"trackName": "Some Song (Remix)"},
        {"trackName": "Some Other Song"},
        {"artistName": "John Doe"},
        {"artistName": ""},
        {"duration": 284},
        {"duration": None},
        {"plainLyrics": None},
        {"plainLyrics": 3},
    ],
)
def test_should_never_give_the_lyrics_of_another_song(changes: dict[str, object]) -> None:
    assert _find(_record(**changes))[0] is None


def test_should_skip_a_malformed_record() -> None:
    assert _find("x", {}, _record())[0] is not None


def test_should_ask_nothing_without_a_word_to_compare() -> None:
    assert _find(_record(), song=Song("???", "Jane Doe", 280)) == (None, [])


@pytest.mark.parametrize("status", [404, 429, 500, 503])
def test_should_find_nothing_when_the_archive_fails(
    status: int, caplog: pytest.LogCaptureFixture
) -> None:
    assert _find(status=status)[0] is None
    assert "Some Song" not in caplog.text


@pytest.mark.parametrize("text", ["<html>", '{"a": 1}'])
def test_should_find_nothing_in_an_unreadable_answer(text: str) -> None:
    http = httpx2.Client(transport=httpx2.MockTransport(lambda _: httpx2.Response(200, text=text)))

    assert LrclibArchive(http).find(_SONG, "en") is None


def test_should_find_nothing_when_the_archive_is_unreachable() -> None:
    def handler(request: httpx2.Request) -> httpx2.Response:
        raise httpx2.ConnectError("unreachable", request=request)

    http = httpx2.Client(transport=httpx2.MockTransport(handler))

    assert LrclibArchive(http).find(_SONG, "en") is None
