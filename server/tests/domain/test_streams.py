import pytest

from ytmusic_server.domain.streams import (
    AudioStream,
    ByteRange,
    RangeUnsatisfiable,
    VideoId,
)


def _stream(**changes: object) -> AudioStream:
    fields: dict[str, object] = {
        "url": "https://rr1---sn-a.googlevideo.com/videoplayback?expire=1",
        "headers": {"User-Agent": "Mozilla/5.0"},
        "size": 1000,
        "mime_type": "audio/webm",
        "available_at": 0.0,
        "expires_at": 3600.0,
    }
    return AudioStream(**{**fields, **changes})  # type: ignore[arg-type]


@pytest.mark.parametrize("raw", ["khnokW3Mw24", "4whD6uAryMs", "a-b_c-d_e-f"])
def test_should_accept_a_youtube_video_id(raw: str) -> None:
    video_id = VideoId.of(raw)

    assert video_id is not None
    assert video_id.value == raw


@pytest.mark.parametrize(
    "raw", ["", "khnokW3Mw2", "khnokW3Mw244", "khnokW3Mw2/", "../../etc/p", "khnokW3Mw2\n"]
)
def test_should_refuse_anything_else(raw: str) -> None:
    assert VideoId.of(raw) is None


def test_should_keep_the_stream_url_out_of_repr() -> None:
    text = repr(_stream())

    assert "googlevideo" not in text
    assert "Mozilla" not in text


@pytest.mark.parametrize(
    ("header", "start", "end"),
    [
        (None, 0, 999),
        ("bytes=0-", 0, 999),
        ("bytes=100-", 100, 999),
        ("bytes=100-199", 100, 199),
        ("bytes=900-5000", 900, 999),
        ("bytes=-100", 900, 999),
        ("bytes=-5000", 0, 999),
    ],
)
def test_should_read_the_requested_range(header: str | None, start: int, end: int) -> None:
    assert ByteRange.of(header, size=1000) == ByteRange(start, end)


@pytest.mark.parametrize("header", ["bytes=1000-", "bytes=1500-1600", "bytes=-0", "bytes=-"])
def test_should_refuse_a_range_outside_the_file(header: str) -> None:
    assert ByteRange.of(header, size=1000) == RangeUnsatisfiable(size=1000)


def test_should_serve_the_whole_file_for_a_reversed_range() -> None:
    # RFC 9110 : une plage invalide est ignorée.
    assert ByteRange.of("bytes=500-100", size=1000) == ByteRange(0, 999)


def test_should_measure_and_split_a_range() -> None:
    byte_range = ByteRange(0, 24)

    assert byte_range.length == 25
    assert byte_range.split(10) == (ByteRange(0, 9), ByteRange(10, 19), ByteRange(20, 24))
