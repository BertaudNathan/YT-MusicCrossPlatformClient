from dataclasses import replace

from tests.fakes import AUDIO, FakeStreamResolver
from ytmusic_server.domain.streams import (
    AudioContainer,
    AudioFormat,
    AudioQuality,
    TrackUnavailable,
    VideoId,
)
from ytmusic_server.infrastructure.cached_stream_resolver import CachedStreamResolver

_FIRST = VideoId("khnokW3Mw24")
_SECOND = VideoId("4whD6uAryMs")
_WEBM = AudioFormat(AudioContainer.WEBM)


class _Clock:
    def __init__(self) -> None:
        self.now = 0.0

    def __call__(self) -> float:
        return self.now


def _cached(inner: FakeStreamResolver, clock: _Clock, capacity: int = 8) -> CachedStreamResolver:
    return CachedStreamResolver(inner, clock, lifetime=3600, margin=600, capacity=capacity)


def test_should_resolve_a_track_once_while_its_stream_lasts() -> None:
    inner, clock = FakeStreamResolver(replace(AUDIO, expires_at=20_000)), _Clock()
    cached = _cached(inner, clock)

    cached.resolve(_FIRST, _WEBM)
    clock.now = 3599
    stream = cached.resolve(_FIRST, _WEBM)

    assert stream == replace(AUDIO, expires_at=20_000)
    assert len(inner.asked) == 1


def test_should_resolve_again_after_an_hour() -> None:
    inner, clock = FakeStreamResolver(replace(AUDIO, expires_at=20_000)), _Clock()
    cached = _cached(inner, clock)

    cached.resolve(_FIRST, _WEBM)
    clock.now = 3600
    cached.resolve(_FIRST, _WEBM)

    assert len(inner.asked) == 2


def test_should_resolve_again_ten_minutes_before_the_url_expires() -> None:
    inner, clock = FakeStreamResolver(replace(AUDIO, expires_at=1000)), _Clock()
    cached = _cached(inner, clock)

    cached.resolve(_FIRST, _WEBM)
    clock.now = 400
    cached.resolve(_FIRST, _WEBM)

    assert len(inner.asked) == 2


def test_should_keep_each_container_apart() -> None:
    inner, clock = FakeStreamResolver(), _Clock()
    cached = _cached(inner, clock)

    cached.resolve(_FIRST, _WEBM)
    cached.resolve(_FIRST, AudioFormat(AudioContainer.MP4))

    assert inner.asked == [("khnokW3Mw24", _WEBM), ("khnokW3Mw24", AudioFormat(AudioContainer.MP4))]


def test_should_not_remember_an_unavailable_track() -> None:
    inner, clock = FakeStreamResolver(TrackUnavailable()), _Clock()
    cached = _cached(inner, clock)

    cached.resolve(_FIRST, _WEBM)
    outcome = cached.resolve(_FIRST, _WEBM)

    assert outcome == TrackUnavailable()
    assert len(inner.asked) == 2


def test_should_forget_the_oldest_track_beyond_capacity() -> None:
    inner, clock = FakeStreamResolver(), _Clock()
    cached = _cached(inner, clock, capacity=1)

    cached.resolve(_FIRST, _WEBM)
    cached.resolve(_SECOND, _WEBM)
    cached.resolve(_FIRST, _WEBM)

    assert [video for video, _ in inner.asked] == ["khnokW3Mw24", "4whD6uAryMs", "khnokW3Mw24"]


def test_should_keep_each_quality_apart() -> None:
    inner, clock = FakeStreamResolver(), _Clock()
    cached = _cached(inner, clock)
    low = AudioFormat(AudioContainer.WEBM, AudioQuality.LOW)

    cached.resolve(_FIRST, _WEBM)
    cached.resolve(_FIRST, low)

    assert inner.asked == [("khnokW3Mw24", _WEBM), ("khnokW3Mw24", low)]
