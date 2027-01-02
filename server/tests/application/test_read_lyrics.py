from tests.fakes import FakeLyrics, FakeLyricsArchive, FakeVerifier
from ytmusic_server.application.read_lyrics import ReadLyrics
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.lyrics import Lyrics, LyricsLine, NoLyrics, Song

_LYRICS = Lyrics((LyricsLine("A made-up line"),), None)
_SONG = Song("Some Song", "Jane Doe", 280)


def test_should_read_the_lyrics_once_the_token_is_verified() -> None:
    verifier, source, archive = FakeVerifier(), FakeLyrics(_LYRICS), FakeLyricsArchive()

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
    source = FakeLyrics(_LYRICS)

    read = ReadLyrics(FakeVerifier(accepted=False), source, FakeLyricsArchive())
    outcome = read("t", "4D7u5KF7SP8", "fr")

    assert outcome == TokenRejected()
    assert source.asked == []


def test_should_look_in_the_archive_for_a_song_without_lyrics() -> None:
    archive = FakeLyricsArchive(_LYRICS)

    outcome = ReadLyrics(FakeVerifier(), FakeLyrics(NoLyrics(_SONG)), archive)("t", "x", "fr")

    assert outcome == _LYRICS
    assert archive.asked == [(_SONG, "fr")]


def test_should_report_missing_lyrics_when_the_archive_has_none() -> None:
    read = ReadLyrics(FakeVerifier(), FakeLyrics(NoLyrics(_SONG)), FakeLyricsArchive())

    assert read("t", "x", "fr") == CatalogItemNotFound()


def test_should_not_ask_the_archive_about_an_unreadable_song() -> None:
    archive = FakeLyricsArchive(_LYRICS)

    outcome = ReadLyrics(FakeVerifier(), FakeLyrics(NoLyrics(None)), archive)("t", "x", "fr")

    assert outcome == CatalogItemNotFound()
    assert archive.asked == []
