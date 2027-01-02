from collections.abc import Callable

import pytest

from tests.fakes import AUDIO
from ytmusic_server.domain.streams import (
    AudioContainer,
    AudioFormat,
    Resolution,
    VideoId,
    YouTubeBlockedError,
    YouTubeUnavailableError,
)
from ytmusic_server.infrastructure.pausing_stream_resolver import PausingStreamResolver

_VIDEO = VideoId("khnokW3Mw24")
_WEBM = AudioFormat(AudioContainer.WEBM)
_MINUTE = 60


class _YouTube:
    """Résolveur et horloge : lève `error` tant qu'il y en a une."""

    def __init__(self) -> None:
        self.now = 1000.0
        self.asked = 0
        self.error: Exception | None = YouTubeBlockedError()
        self.meanwhile: Callable[[], None] = lambda: None
        self.pausing = PausingStreamResolver(self, lambda: self.now)

    def resolve(self, video_id: VideoId, audio_format: AudioFormat) -> Resolution:
        self.asked += 1
        self.meanwhile()
        if self.error:
            raise self.error
        return AUDIO

    def refused(self) -> float:
        with pytest.raises(YouTubeBlockedError) as caught:
            self.pausing.resolve(_VIDEO, _WEBM)
        return caught.value.retry_after


def test_should_ask_nothing_more_once_blocked() -> None:
    youtube = _YouTube()
    assert youtube.refused() == 15 * _MINUTE

    youtube.now += 5 * _MINUTE

    assert youtube.refused() == 10 * _MINUTE
    assert youtube.asked == 1


def test_should_start_again_after_the_pause() -> None:
    youtube = _YouTube()
    youtube.refused()
    youtube.now += 15 * _MINUTE
    youtube.error = None

    assert youtube.pausing.resolve(_VIDEO, _WEBM) == AUDIO
    assert youtube.pausing.resolve(_VIDEO, _WEBM) == AUDIO

    youtube.error = YouTubeBlockedError()
    assert youtube.refused() == 15 * _MINUTE


def test_should_pause_longer_each_time_two_hours_at_most() -> None:
    youtube = _YouTube()
    pauses = []
    for _ in range(5):
        pauses.append(youtube.refused() / _MINUTE)
        youtube.now += pauses[-1] * _MINUTE

    assert pauses == [15, 30, 60, 120, 120]


def test_should_try_a_single_track_after_the_pause() -> None:
    youtube = _YouTube()
    youtube.refused()
    youtube.now += 15 * _MINUTE
    others: list[float] = []

    def ask_another() -> None:
        youtube.meanwhile = lambda: None
        others.append(youtube.refused())

    youtube.meanwhile = ask_another
    youtube.refused()

    assert others == [_MINUTE]
    assert youtube.asked == 2


def test_should_count_simultaneous_refusals_as_one() -> None:
    youtube = _YouTube()

    def refuse_another() -> None:
        youtube.meanwhile = lambda: None
        youtube.refused()

    youtube.meanwhile = refuse_another

    assert youtube.refused() == 15 * _MINUTE


def test_should_not_pause_for_another_failure() -> None:
    youtube = _YouTube()
    youtube.error = YouTubeUnavailableError("unreachable")
    for _ in range(2):
        with pytest.raises(YouTubeUnavailableError):
            youtube.pausing.resolve(_VIDEO, _WEBM)

    assert youtube.asked == 2
