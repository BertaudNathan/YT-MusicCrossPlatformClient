"""Paroles minutées gardées à côté du cache audio (ADR 0040)."""

import os
from pathlib import Path

import pytest

from ytmusic_server.domain.lyrics import Lyrics, LyricsLine
from ytmusic_server.infrastructure.file_lyrics_cache import FileLyricsCache

_LYRICS = Lyrics(
    (LyricsLine("Une ligne inventée", 0), LyricsLine("", 1500), LyricsLine("Another one", 2000)),
    "Source: Example",
)
_VIDEO = "5NV6Rdv1a3I"


def test_should_keep_lyrics_after_a_restart(tmp_path: Path) -> None:
    FileLyricsCache(tmp_path).keep(_VIDEO, "fr", _LYRICS)

    assert FileLyricsCache(tmp_path).find(_VIDEO, "fr") == _LYRICS


def test_should_tell_apart_tracks_and_languages(tmp_path: Path) -> None:
    cache = FileLyricsCache(tmp_path)
    cache.keep(_VIDEO, "fr", _LYRICS)

    assert cache.find(_VIDEO, "en") is None
    assert cache.find(_VIDEO.lower(), "fr") is None


@pytest.mark.parametrize(
    "content",
    ["", "{", "[]", '{"lines": [], "source": null}', '{"lines": [{"text": "x"}], "source": 3}'],
)
def test_should_forget_a_damaged_file(tmp_path: Path, content: str) -> None:
    cache = FileLyricsCache(tmp_path)
    cache.keep(_VIDEO, "fr", _LYRICS)
    (file,) = tmp_path.iterdir()
    file.write_text(content, encoding="utf-8")

    assert cache.find(_VIDEO, "fr") is None
    assert list(tmp_path.iterdir()) == []


def test_should_drop_the_lyrics_read_the_longest_ago(tmp_path: Path) -> None:
    cache = FileLyricsCache(tmp_path, entries=2)
    for age, video in ((300, "a"), (200, "b")):
        cache.keep(video, "fr", _LYRICS)
        for file in tmp_path.glob(f"{video.encode().hex()}.*"):
            os.utime(file, (1_000_000 - age, 1_000_000 - age))
    cache.find("a", "fr")

    cache.keep("c", "fr", _LYRICS)

    assert [cache.find(video, "fr") is not None for video in "abc"] == [True, False, True]


def test_should_leave_the_other_files_alone(tmp_path: Path) -> None:
    (tmp_path / "35.webm.high.audio").write_bytes(b"audio")
    cache = FileLyricsCache(tmp_path, entries=1)

    cache.keep("a", "fr", _LYRICS)
    cache.keep("b", "fr", _LYRICS)

    assert (tmp_path / "35.webm.high.audio").exists()
    assert len(list(tmp_path.iterdir())) == 2


def test_should_do_without_an_unusable_folder(tmp_path: Path) -> None:
    cache = FileLyricsCache(tmp_path / "missing")

    cache.keep(_VIDEO, "fr", _LYRICS)

    assert cache.find(_VIDEO, "fr") is None
