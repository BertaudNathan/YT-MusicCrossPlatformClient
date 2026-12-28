import logging
from pathlib import Path

import pytest

from ytmusic_server.infrastructure.audio_cache_settings import audio_cache_from

_DIR, _MAX = "YTM_AUDIO_CACHE_DIR", "YTM_AUDIO_CACHE_MAX_GB"


def test_should_open_the_chosen_folder(tmp_path: Path) -> None:
    cache = audio_cache_from({_DIR: str(tmp_path / "audio"), _MAX: "2"})

    assert cache is not None
    assert cache.folder == tmp_path / "audio"
    assert cache.limit == 2_000_000_000


@pytest.mark.parametrize("maximum", [None, "", "0"])
def test_should_have_no_cache_by_default(
    tmp_path: Path, maximum: str | None, caplog: pytest.LogCaptureFixture
) -> None:
    env = {_DIR: str(tmp_path / "audio")} | ({} if maximum is None else {_MAX: maximum})

    assert audio_cache_from(env) is None
    assert not (tmp_path / "audio").exists()
    assert caplog.records == []


@pytest.mark.parametrize("maximum", ["-1", "two", "1.5", "²"])
def test_should_warn_about_an_invalid_size(
    tmp_path: Path, maximum: str, caplog: pytest.LogCaptureFixture
) -> None:
    with caplog.at_level(logging.WARNING):
        assert audio_cache_from({_DIR: str(tmp_path), _MAX: maximum}) is None

    assert _MAX in caplog.text


def test_should_warn_when_the_folder_is_missing(caplog: pytest.LogCaptureFixture) -> None:
    with caplog.at_level(logging.WARNING):
        assert audio_cache_from({_MAX: "2"}) is None

    assert _DIR in caplog.text


def test_should_start_without_cache_when_the_folder_cannot_be_used(
    tmp_path: Path, caplog: pytest.LogCaptureFixture
) -> None:
    (tmp_path / "file").write_bytes(b"")

    with caplog.at_level(logging.WARNING):
        assert audio_cache_from({_DIR: str(tmp_path / "file"), _MAX: "2"}) is None

    assert _DIR in caplog.text
