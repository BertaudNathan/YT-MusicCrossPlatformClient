import pytest

from tests.fakes import FakeLyrics, FakeLyricsArchive, FakeLyricsCache, FakeVerifier
from ytmusic_server.application.read_lyrics import ReadLyrics
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.lyrics import Lyrics, LyricsLine, Song, TrackLyrics

_PLAIN = Lyrics((LyricsLine("A made-up line"),), "one")
_LYRICS = Lyrics((LyricsLine("A made-up line", 0),), "one")
_OTHER = Lyrics((LyricsLine("A made-up line", 0),), "other")
_SONG = Song("Some Song", "Jane Doe", 280)


def test_should_read_the_lyrics_once_the_token_is_verified() -> None:
    verifier, source, archive = (
        FakeVerifier(),
        FakeLyrics(TrackLyrics(_LYRICS, _SONG)),
        FakeLyricsArchive(),
    )

    assert ReadLyrics(verifier, source, archive)("ya29.t", "4D7u5KF7SP8", "fr") == _LYRICS
    assert archive.asked == []
    assert verifier.tokens == ["ya29.t"]
    assert source.asked == [("4D7u5KF7SP8", "fr")]


def test_should_report_missing_lyrics() -> None:
    source = FakeLyrics(CatalogItemNotFound())

    assert (
        ReadLyrics(FakeVerifier(), source, FakeLyricsArchive())("t", "x", "fr")
        == CatalogItemNotFound()
    )


def test_should_ask_nothing_for_a_rejected_token() -> None:
    source = FakeLyrics(TrackLyrics(_LYRICS, _SONG))

    read = ReadLyrics(FakeVerifier(accepted=False), source, FakeLyricsArchive())
    outcome = read("t", "4D7u5KF7SP8", "fr")

    assert outcome == TokenRejected()
    assert source.asked == []


def test_should_look_in_the_archive_for_a_song_without_lyrics() -> None:
    archive = FakeLyricsArchive(_LYRICS)

    outcome = ReadLyrics(FakeVerifier(), FakeLyrics(TrackLyrics(None, _SONG)), archive)(
        "t", "x", "fr"
    )

    assert outcome == _LYRICS
    assert archive.asked == [(_SONG, "fr")]


def test_should_report_missing_lyrics_when_the_archive_has_none() -> None:
    read = ReadLyrics(FakeVerifier(), FakeLyrics(TrackLyrics(None, _SONG)), FakeLyricsArchive())

    assert read("t", "x", "fr") == CatalogItemNotFound()


def test_should_not_ask_the_archive_about_an_unreadable_song() -> None:
    archive = FakeLyricsArchive(_LYRICS)

    outcome = ReadLyrics(FakeVerifier(), FakeLyrics(TrackLyrics(None, None)), archive)(
        "t", "x", "fr"
    )

    assert outcome == CatalogItemNotFound()
    assert archive.asked == []


def test_should_prefer_the_timed_lyrics_of_the_archive_to_a_plain_text() -> None:
    source, archive = FakeLyrics(TrackLyrics(_PLAIN, _SONG)), FakeLyricsArchive(_OTHER)

    assert ReadLyrics(FakeVerifier(), source, archive)("t", "x", "fr") == _OTHER


@pytest.mark.parametrize("found", [None, Lyrics((LyricsLine("Plain too"),), "other")])
def test_should_keep_the_plain_text_when_the_archive_has_no_times(found: Lyrics | None) -> None:
    source = FakeLyrics(TrackLyrics(_PLAIN, _SONG))

    assert ReadLyrics(FakeVerifier(), source, FakeLyricsArchive(found))("t", "x", "fr") == _PLAIN


def test_should_keep_the_plain_text_of_an_unreadable_song() -> None:
    source = FakeLyrics(TrackLyrics(_PLAIN, None))

    assert ReadLyrics(FakeVerifier(), source, FakeLyricsArchive(_OTHER))("t", "x", "fr") == _PLAIN


def test_should_keep_timed_lyrics_and_serve_them_without_asking_again() -> None:
    verifier, cache = FakeVerifier(), FakeLyricsCache()
    source = FakeLyrics(TrackLyrics(_LYRICS, _SONG))
    read = ReadLyrics(verifier, source, FakeLyricsArchive(), cache)

    assert read("t", "x", "fr") == _LYRICS
    assert read("t", "x", "fr") == _LYRICS

    assert source.asked == [("x", "fr")]
    assert verifier.tokens == ["t", "t"]


def test_should_not_keep_lyrics_that_may_still_get_times() -> None:
    cache = FakeLyricsCache()
    source = FakeLyrics(TrackLyrics(_PLAIN, _SONG))

    ReadLyrics(FakeVerifier(), source, FakeLyricsArchive(), cache)("t", "x", "fr")

    assert cache.kept == {}


def test_should_never_serve_kept_lyrics_to_a_rejected_token() -> None:
    cache = FakeLyricsCache()
    cache.keep("x", "fr", _LYRICS)
    source = FakeLyrics(TrackLyrics(None, None))

    read = ReadLyrics(FakeVerifier(accepted=False), source, FakeLyricsArchive(), cache)

    assert read("t", "x", "fr") == TokenRejected()
