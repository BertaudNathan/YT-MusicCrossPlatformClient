import os
from collections.abc import Iterator
from dataclasses import replace
from pathlib import Path

import pytest

from tests.fakes import AUDIO
from ytmusic_server.domain.streams import (
    AudioContainer,
    AudioFormat,
    AudioQuality,
    ByteRange,
    KeptAudio,
    VideoId,
    YouTubeUnavailableError,
)
from ytmusic_server.infrastructure.audio_cache_file import HEADER_BYTES
from ytmusic_server.infrastructure.file_audio_cache import FileAudioCache

_WEBM = AudioFormat(AudioContainer.WEBM)
_BYTES = bytes(range(250)) * 4  # 1000 octets, comme AUDIO.size
_ENTRY = len(_BYTES) + HEADER_BYTES
_FIRST, _SECOND, _THIRD = (VideoId(f"video-{n:05d}") for n in range(3))


def _cache(folder: Path, *, entries: int = 10, free: int = 10**9) -> FileAudioCache:
    return FileAudioCache(folder, entries * _ENTRY, margin=1000, free=lambda _: free)


def _chunks(data: bytes = _BYTES) -> Iterator[bytes]:
    return (data[start : start + 300] for start in range(0, len(data), 300))


def _record(cache: FileAudioCache, video: VideoId, *, played: float | None = None) -> bytes:
    """Relaie le titre en entier ; [played] : heure de sa dernière lecture."""
    before = set(cache.folder.iterdir())
    relayed = b"".join(cache.record(video, _WEBM, AUDIO, _chunks()))
    if played is not None:
        for path in set(cache.folder.iterdir()) - before:
            os.utime(path, (played, played))
    return relayed


def test_should_keep_a_track_relayed_to_its_end(tmp_path: Path) -> None:
    cache = _cache(tmp_path)

    relayed = _record(cache, _FIRST)

    assert relayed == _BYTES
    assert cache.find(_FIRST, _WEBM) == KeptAudio(size=1000, mime_type="audio/webm")
    assert b"".join(cache.read(_FIRST, _WEBM, ByteRange(0, 999))) == _BYTES
    assert b"".join(cache.read(_FIRST, _WEBM, ByteRange(100, 349))) == _BYTES[100:350]


def test_should_keep_tracks_after_a_restart(tmp_path: Path) -> None:
    _record(_cache(tmp_path), _FIRST)

    assert _cache(tmp_path).find(_FIRST, _WEBM) is not None


def test_should_keep_each_container_and_quality_apart(tmp_path: Path) -> None:
    cache = _cache(tmp_path)
    _record(cache, _FIRST)

    assert cache.find(_FIRST, AudioFormat(AudioContainer.MP4)) is None
    assert cache.find(_FIRST, AudioFormat(AudioContainer.WEBM, AudioQuality.LOW)) is None


def test_should_tell_apart_ids_that_differ_only_by_case(tmp_path: Path) -> None:
    cache = _cache(tmp_path)
    _record(cache, VideoId("abcdefghijk"))

    assert cache.find(VideoId("ABCDEFGHIJK"), _WEBM) is None


def test_should_not_serve_a_track_still_being_relayed(tmp_path: Path) -> None:
    cache = _cache(tmp_path)
    relay = cache.record(_FIRST, _WEBM, AUDIO, _chunks())
    next(relay)

    assert cache.find(_FIRST, _WEBM) is None


def test_should_forget_a_relay_the_client_gave_up(tmp_path: Path) -> None:
    cache = _cache(tmp_path)
    relay = cache.record(_FIRST, _WEBM, AUDIO, _chunks())
    next(relay)

    del relay

    assert list(tmp_path.iterdir()) == []


def test_should_keep_the_track_before_handing_over_its_last_bytes(tmp_path: Path) -> None:
    cache = _cache(tmp_path)
    relay = cache.record(_FIRST, _WEBM, AUDIO, _chunks())

    # Le client ferme dès qu'il a tout reçu : la fin de l'itération peut ne jamais venir.
    for _ in range(4):
        next(relay)

    assert cache.find(_FIRST, _WEBM) is not None


def test_should_count_a_kept_track_once_while_its_client_finishes(tmp_path: Path) -> None:
    cache = _cache(tmp_path, entries=2)
    relay = cache.record(_FIRST, _WEBM, AUDIO, _chunks())
    for _ in range(4):
        next(relay)

    _record(cache, _SECOND)

    assert cache.find(_FIRST, _WEBM) is not None
    assert cache.find(_SECOND, _WEBM) is not None


def test_should_not_disturb_a_new_relay_of_the_track_when_the_first_ends(tmp_path: Path) -> None:
    cache = _cache(tmp_path)
    first = cache.record(_FIRST, _WEBM, AUDIO, _chunks())
    for _ in range(4):
        next(first)
    second = cache.record(_FIRST, _WEBM, AUDIO, _chunks())
    next(second)

    del first

    assert len(b"".join(second)) == 700
    assert cache.find(_FIRST, _WEBM) is not None
    assert len(list(tmp_path.iterdir())) == 1


def test_should_forget_a_relay_youtube_cut(tmp_path: Path) -> None:
    def cut() -> Iterator[bytes]:
        yield _BYTES[:300]
        raise YouTubeUnavailableError("googlevideo dropped")

    cache = _cache(tmp_path)

    with pytest.raises(YouTubeUnavailableError):
        list(cache.record(_FIRST, _WEBM, AUDIO, cut()))

    assert list(tmp_path.iterdir()) == []


@pytest.mark.parametrize("data", [_BYTES[:900], _BYTES + b"more"], ids=["shorter", "longer"])
def test_should_not_keep_a_track_of_another_size(tmp_path: Path, data: bytes) -> None:
    cache = _cache(tmp_path)

    relayed = b"".join(cache.record(_FIRST, _WEBM, AUDIO, iter([data])))

    assert relayed == data
    assert list(tmp_path.iterdir()) == []


def test_should_relay_twice_at_once_and_keep_once(tmp_path: Path) -> None:
    cache = _cache(tmp_path)
    first = cache.record(_FIRST, _WEBM, AUDIO, _chunks())
    head = next(first)

    assert _record(cache, _FIRST) == _BYTES
    assert head + b"".join(first) == _BYTES
    assert len(list(tmp_path.iterdir())) == 1


def test_should_replace_the_track_played_longest_ago(tmp_path: Path) -> None:
    cache = _cache(tmp_path, entries=2)
    _record(cache, _FIRST, played=100)
    _record(cache, _SECOND, played=200)
    list(cache.read(_FIRST, _WEBM, ByteRange(0, 9)))

    _record(cache, _THIRD)

    kept = [cache.find(video, _WEBM) is not None for video in (_FIRST, _SECOND, _THIRD)]
    assert kept == [True, False, True]


def test_should_not_count_a_preparation_as_a_play(tmp_path: Path) -> None:
    cache = _cache(tmp_path, entries=2)
    _record(cache, _FIRST, played=100)
    _record(cache, _SECOND, played=200)
    cache.find(_FIRST, _WEBM)

    _record(cache, _THIRD)

    assert cache.find(_FIRST, _WEBM) is None


def test_should_count_the_tracks_being_relayed_in_the_limit(tmp_path: Path) -> None:
    cache = _cache(tmp_path, entries=1)
    relay = cache.record(_FIRST, _WEBM, AUDIO, _chunks())
    next(relay)

    assert _record(cache, _SECOND) == _BYTES

    assert cache.find(_SECOND, _WEBM) is None


def test_should_relay_a_track_larger_than_the_limit_and_remove_nothing(tmp_path: Path) -> None:
    cache = _cache(tmp_path, entries=1)
    _record(cache, _FIRST)
    large = replace(AUDIO, size=5000)

    relayed = b"".join(cache.record(_SECOND, _WEBM, large, _chunks(_BYTES * 5)))

    assert relayed == _BYTES * 5
    assert cache.find(_FIRST, _WEBM) is not None
    assert cache.find(_SECOND, _WEBM) is None


def test_should_leave_the_free_space_margin_alone(tmp_path: Path) -> None:
    _record(_cache(tmp_path), _FIRST)
    # Même en supprimant tout, la marge manquerait : rien n'est supprimé ni gardé.
    cache = _cache(tmp_path, free=0)

    assert _record(cache, _SECOND) == _BYTES

    assert cache.find(_FIRST, _WEBM) is not None
    assert cache.find(_SECOND, _WEBM) is None


def test_should_replace_a_track_when_the_disk_is_almost_full(tmp_path: Path) -> None:
    _record(_cache(tmp_path), _FIRST)
    cache = _cache(tmp_path, free=1000)

    _record(cache, _SECOND)

    assert cache.find(_FIRST, _WEBM) is None
    assert cache.find(_SECOND, _WEBM) is not None


def _flip_last_byte(data: bytes) -> bytes:
    return data[:-1] + bytes([data[-1] ^ 1])


@pytest.mark.parametrize(
    "damage",
    [
        _flip_last_byte,
        lambda data: data[:-1],
        lambda data: b"",
        lambda data: b"[]".ljust(HEADER_BYTES) + data[HEADER_BYTES:],
        lambda data: data.replace(b"audio/webm", b"text/html ", 1),
        lambda data: data.replace(b'"size": 1000', b'"size": "10"', 1),
        lambda data: data.replace(b'"audio/webm"', b"[1234567890]", 1),
    ],
    ids=["changed", "cut", "empty", "header", "type", "size", "list"],
)
def test_should_remove_a_damaged_track(tmp_path: Path, damage: object) -> None:
    cache = _cache(tmp_path)
    _record(cache, _FIRST)
    [path] = tmp_path.iterdir()
    path.write_bytes(damage(path.read_bytes()))  # type: ignore[operator]

    assert cache.find(_FIRST, _WEBM) is None
    assert list(tmp_path.iterdir()) == []


def test_should_ignore_a_track_it_cannot_read(tmp_path: Path) -> None:
    cache = _cache(tmp_path)
    _record(cache, _FIRST)
    [path] = tmp_path.iterdir()
    path.unlink()
    path.mkdir()

    assert cache.find(_FIRST, _WEBM) is None
    with pytest.raises(YouTubeUnavailableError):
        cache.read(_FIRST, _WEBM, ByteRange(0, 9))


def test_should_keep_relaying_when_the_disk_refuses_the_track(tmp_path: Path) -> None:
    folder = tmp_path / "audio"
    cache = _cache(folder)
    folder.rmdir()

    assert b"".join(cache.record(_FIRST, _WEBM, AUDIO, _chunks())) == _BYTES


def test_should_keep_relaying_when_the_disk_fails_midway(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    cache = _cache(tmp_path)
    relay = cache.record(_FIRST, _WEBM, AUDIO, _chunks())
    head = next(relay)

    class _FullDisk:
        def update(self, data: bytes) -> None:
            raise OSError("disk full")

    writer = relay.gi_frame.f_locals["writer"]  # type: ignore[attr-defined]
    monkeypatch.setattr(writer, "_digest", _FullDisk())

    assert head + b"".join(relay) == _BYTES
    assert list(tmp_path.iterdir()) == []


def test_should_keep_relaying_when_the_track_cannot_be_put_in_place(tmp_path: Path) -> None:
    cache = _cache(tmp_path)
    _record(cache, _FIRST)
    [path] = tmp_path.iterdir()
    path.unlink()
    path.mkdir()

    assert _record(cache, _FIRST) == _BYTES
    assert list(tmp_path.iterdir()) == [path]


def test_should_apply_a_lower_limit_when_starting(tmp_path: Path) -> None:
    cache = _cache(tmp_path)
    _record(cache, _FIRST, played=100)
    _record(cache, _SECOND, played=200)

    lowered = _cache(tmp_path, entries=1)

    assert lowered.find(_FIRST, _WEBM) is None
    assert lowered.find(_SECOND, _WEBM) is not None


def test_should_only_ever_remove_its_own_files(tmp_path: Path) -> None:
    cache = _cache(tmp_path)
    _record(cache, _FIRST)
    [path] = tmp_path.iterdir()
    interrupted = path.with_name(path.name + ".part")
    interrupted.write_bytes(b"x")
    others = [tmp_path / "holiday.webm", tmp_path / "thesis.part"]
    for other in others:
        other.write_bytes(b"x" * 5000)

    FileAudioCache(tmp_path, 1, margin=0, free=lambda _: 10**9)

    assert sorted(tmp_path.iterdir()) == sorted(others)
