from dataclasses import replace

from tests.fakes import AUDIO, FakeStreamResolver, FakeVerifier
from ytmusic_server.application.stream_track import StreamTrack
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.streams import (
    AudioContainer,
    AudioFormat,
    ByteRange,
    RangeUnsatisfiable,
    Resolution,
    StreamPlan,
    TrackUnavailable,
    VideoId,
)

_VIDEO = VideoId("khnokW3Mw24")
_NOW = 1000.0


class _Waits:
    def __init__(self) -> None:
        self.slept: list[float] = []

    def sleep(self, seconds: float) -> None:
        self.slept.append(seconds)


def _use_case(
    outcome: Resolution = AUDIO, *, accepted: bool = True
) -> tuple[StreamTrack, FakeStreamResolver, _Waits]:
    resolver, waits = FakeStreamResolver(outcome), _Waits()
    use_case = StreamTrack(FakeVerifier(accepted=accepted), resolver, lambda: _NOW, waits.sleep)
    return use_case, resolver, waits


def test_should_plan_the_whole_file_without_range() -> None:
    use_case, resolver, _ = _use_case()

    plan = use_case("ya29.access", _VIDEO, AudioFormat(AudioContainer.MP4), None)

    assert plan == StreamPlan(AUDIO, ByteRange(0, 999), partial=False)
    assert resolver.asked == [("khnokW3Mw24", AudioFormat(AudioContainer.MP4))]


def test_should_plan_the_requested_range() -> None:
    use_case, _, _ = _use_case()

    plan = use_case("ya29.access", _VIDEO, AudioFormat(AudioContainer.WEBM), "bytes=100-")

    assert plan == StreamPlan(AUDIO, ByteRange(100, 999), partial=True)


def test_should_check_the_token_before_resolving() -> None:
    use_case, resolver, _ = _use_case(accepted=False)

    outcome = use_case("ya29.stale", _VIDEO, AudioFormat(AudioContainer.WEBM), None)

    assert outcome == TokenRejected()
    assert resolver.asked == []


def test_should_report_an_unavailable_track() -> None:
    use_case, _, _ = _use_case(TrackUnavailable())

    assert (
        use_case("ya29.access", _VIDEO, AudioFormat(AudioContainer.WEBM), None)
        == TrackUnavailable()
    )


def test_should_refuse_a_range_outside_the_file_without_waiting() -> None:
    use_case, _, waits = _use_case(replace(AUDIO, available_at=_NOW + 5))

    outcome = use_case("ya29.access", _VIDEO, AudioFormat(AudioContainer.WEBM), "bytes=5000-")

    assert outcome == RangeUnsatisfiable(size=1000)
    assert waits.slept == []


def test_should_wait_until_youtube_serves_the_stream() -> None:
    use_case, _, waits = _use_case(replace(AUDIO, available_at=_NOW + 4.5))

    use_case("ya29.access", _VIDEO, AudioFormat(AudioContainer.WEBM), None)

    assert waits.slept == [4.5]


def test_should_not_wait_for_a_stream_already_served() -> None:
    use_case, _, waits = _use_case(replace(AUDIO, available_at=_NOW - 1))

    use_case("ya29.access", _VIDEO, AudioFormat(AudioContainer.WEBM), None)

    assert waits.slept == []
