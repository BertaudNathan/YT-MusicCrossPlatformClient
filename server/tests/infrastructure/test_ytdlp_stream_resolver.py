from collections.abc import Mapping
from typing import Any

import pytest
from yt_dlp.networking.exceptions import TransportError
from yt_dlp.utils import DownloadError, ExtractorError

from ytmusic_server.domain.streams import (
    AudioContainer,
    AudioFormat,
    AudioQuality,
    AudioStream,
    TrackUnavailable,
    VideoId,
    YouTubeBlockedError,
    YouTubeUnavailableError,
)
from ytmusic_server.infrastructure.ytdlp_stream_resolver import YtDlpStreamResolver

_VIDEO = VideoId("khnokW3Mw24")
_NOW = 1_796_900_000.0
_WEBM = AudioFormat(AudioContainer.WEBM)
_URL = (
    "https://rr2---sn-u12.googlevideo.com/videoplayback?expire=1796934586"
    "&itag=251&clen=6126038&c=TVHTML5&sig=abc"
)
_INFO: dict[str, Any] = {
    "url": _URL,
    "ext": "webm",
    "vcodec": "none",
    "acodec": "opus",
    "filesize": 6126038,
    "available_at": 1_796_900_004,
    "http_headers": {"User-Agent": "Mozilla/5.0", "Accept-Language": "en-us,en;q=0.5"},
}


class _Extractor:
    def __init__(self, outcome: Mapping[str, Any] | Exception) -> None:
        self._outcome = outcome
        self.calls: list[tuple[str, str]] = []

    def __call__(self, url: str, format_selector: str) -> Mapping[str, Any]:
        self.calls.append((url, format_selector))
        if isinstance(self._outcome, Exception):
            raise self._outcome
        return self._outcome


def _resolve(
    outcome: Mapping[str, Any] | Exception,
    audio_format: AudioFormat = _WEBM,
) -> tuple[object, _Extractor]:
    extract = _Extractor(outcome)
    resolver = YtDlpStreamResolver(extract, clock=lambda: _NOW)
    return resolver.resolve(_VIDEO, audio_format), extract


def _download_error(cause: Exception) -> DownloadError:
    try:
        raise cause
    except Exception as caught:  # reproduit le `exc_info` posé par yt-dlp
        assert caught.__traceback__ is not None
        return DownloadError(f"ERROR: {caught}", (type(caught), caught, caught.__traceback__))


def _network_error() -> DownloadError:
    try:
        raise TransportError("connection reset")
    except TransportError:
        cause = ExtractorError("Unable to download API page")
    return _download_error(cause)


def test_should_resolve_the_best_audio_of_the_track() -> None:
    stream, extract = _resolve(_INFO)

    assert stream == AudioStream(
        url=_URL,
        headers={"User-Agent": "Mozilla/5.0", "Accept-Language": "en-us,en;q=0.5"},
        size=6126038,
        mime_type="audio/webm",
        available_at=1_796_900_004.0,
        expires_at=1_796_934_586.0,
    )
    url, selector = extract.calls[0]
    assert url == "https://www.youtube.com/watch?v=khnokW3Mw24"
    assert selector.startswith("bestaudio")


def test_should_ask_for_aac_for_apple_devices() -> None:
    m4a = {**_INFO, "ext": "m4a", "acodec": "mp4a.40.2"}

    stream, extract = _resolve(m4a, AudioFormat(AudioContainer.MP4))

    assert isinstance(stream, AudioStream)
    assert stream.mime_type == "audio/mp4"
    assert extract.calls[0][1] == "bestaudio[ext=m4a]"


@pytest.mark.parametrize(
    ("audio_format", "selector"),
    [
        (AudioFormat(AudioContainer.WEBM), "bestaudio[ext=webm]/bestaudio"),
        (
            AudioFormat(AudioContainer.WEBM, AudioQuality.NORMAL),
            "bestaudio[ext=webm][abr<=100]/bestaudio[ext=webm]/bestaudio",
        ),
        (
            AudioFormat(AudioContainer.WEBM, AudioQuality.LOW),
            "worstaudio[ext=webm]/worstaudio",
        ),
        (AudioFormat(AudioContainer.MP4, AudioQuality.NORMAL), "bestaudio[ext=m4a]"),
        (
            AudioFormat(AudioContainer.MP4, AudioQuality.LOW),
            "worstaudio[ext=m4a]/bestaudio[ext=m4a]",
        ),
    ],
)
def test_should_ask_for_the_chosen_quality(audio_format: AudioFormat, selector: str) -> None:
    _, extract = _resolve(_INFO, audio_format)

    assert extract.calls[0][1] == selector


def test_should_read_the_size_from_the_url_when_missing() -> None:
    stream, _ = _resolve({**_INFO, "filesize": None})

    assert isinstance(stream, AudioStream)
    assert stream.size == 6126038


def test_should_expire_in_an_hour_without_expiry_in_the_url() -> None:
    stream, _ = _resolve({**_INFO, "url": _URL.replace("expire=1796934586&", "")})

    assert isinstance(stream, AudioStream)
    assert stream.expires_at == _NOW + 3600


def test_should_be_available_at_once_without_delay() -> None:
    stream, _ = _resolve({**_INFO, "available_at": None})

    assert isinstance(stream, AudioStream)
    assert stream.available_at == 0.0


@pytest.mark.parametrize(
    "error",
    [
        _download_error(ExtractorError("Video unavailable", expected=True)),
        _download_error(ExtractorError("Requested format is not available", expected=True)),
        _download_error(ExtractorError("Private video", expected=True)),
    ],
)
def test_should_report_a_track_youtube_will_not_serve(error: DownloadError) -> None:
    outcome, _ = _resolve(error)

    assert outcome == TrackUnavailable()


@pytest.mark.parametrize(
    "error",
    [
        _network_error(),
        _download_error(ExtractorError("unable to extract player response")),
        DownloadError("ERROR: unknown"),
    ],
)
def test_should_report_youtube_as_unavailable(error: DownloadError) -> None:
    with pytest.raises(YouTubeUnavailableError) as caught:
        _resolve(error)

    assert not isinstance(caught.value, YouTubeBlockedError)


@pytest.mark.parametrize(
    "message",
    [
        "Sign in to confirm you’re not a bot",  # noqa: RUF001 — texte exact de YouTube
        "Unable to download API page: HTTP Error 429: Too Many Requests",
    ],
)
def test_should_tell_when_youtube_blocks_the_server(message: str) -> None:
    with pytest.raises(YouTubeBlockedError):
        _resolve(_download_error(ExtractorError(message, expected=True)))


@pytest.mark.parametrize(
    "changes",
    [
        {"url": "http://rr2---sn-u12.googlevideo.com/videoplayback?clen=1"},
        {"url": "https://evil.example.org/googlevideo.com/videoplayback?clen=1"},
        {"url": "https://googlevideo.com.evil.example.org/videoplayback?clen=1"},
        {"url": None},
        {"ext": "mhtml"},
        {"vcodec": "avc1.4d401f"},
        {"filesize": None, "url": _URL.replace("clen=6126038&", "")},
        {"http_headers": {"User-Agent": 42}},
    ],
)
def test_should_refuse_an_unexpected_answer(changes: dict[str, Any]) -> None:
    with pytest.raises(YouTubeUnavailableError):
        _resolve({**_INFO, **changes})


def test_should_keep_the_stream_url_out_of_errors() -> None:
    with pytest.raises(YouTubeUnavailableError) as raised:
        _resolve({**_INFO, "ext": "mhtml"})

    assert "googlevideo" not in str(raised.value)
