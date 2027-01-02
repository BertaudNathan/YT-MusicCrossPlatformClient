"""Résolution des flux audio avec yt-dlp et Deno, sans compte ni cookie (ADR 0011).

Seul l'extracteur YouTube est utilisé, sur une URL construite ici à partir d'un `VideoId`
validé : yt-dlp n'ouvre jamais une adresse venue du client. L'URL du flux n'apparaît dans
aucune erreur ni aucun journal."""

import time
from collections.abc import Callable, Mapping
from typing import TYPE_CHECKING, Any, Final
from urllib.parse import parse_qs, urlsplit

from yt_dlp import YoutubeDL
from yt_dlp.networking.exceptions import network_exceptions
from yt_dlp.utils import DownloadError, ExtractorError

from ytmusic_server.domain.streams import (
    AudioContainer,
    AudioFormat,
    AudioQuality,
    AudioStream,
    Resolution,
    TrackUnavailable,
    VideoId,
    YouTubeBlockedError,
    YouTubeUnavailableError,
)

if TYPE_CHECKING:
    from yt_dlp import _YoutubeDLOptions

type Extractor = Callable[[str, str], Mapping[str, Any]]

_WATCH_URL: Final = "https://www.youtube.com/watch?v="
_STREAM_HOST: Final = ".googlevideo.com"
_DEFAULT_LIFETIME: Final = 3600.0
_WEBM: Final = AudioContainer.WEBM
_MP4: Final = AudioContainer.MP4
# Opus : 249 (~50 kbit/s), 250 (~70), 251 (~160) ; AAC : 139 (48, rare), 140 (128).
_FORMATS: Final = {
    AudioFormat(_WEBM, AudioQuality.HIGH): "bestaudio[ext=webm]/bestaudio",
    AudioFormat(_WEBM, AudioQuality.NORMAL): (
        "bestaudio[ext=webm][abr<=100]/bestaudio[ext=webm]/bestaudio"
    ),
    AudioFormat(_WEBM, AudioQuality.LOW): "worstaudio[ext=webm]/worstaudio",
    AudioFormat(_MP4, AudioQuality.HIGH): "bestaudio[ext=m4a]",
    AudioFormat(_MP4, AudioQuality.NORMAL): "bestaudio[ext=m4a]",
    AudioFormat(_MP4, AudioQuality.LOW): "worstaudio[ext=m4a]/bestaudio[ext=m4a]",
}
_MIME_TYPES: Final = {"webm": "audio/webm", "m4a": "audio/mp4", "mp4": "audio/mp4"}
# YouTube bloque le serveur, pas le titre : panne, pas titre indisponible.
_BLOCKED: Final = ("not a bot", "HTTP Error 429")


class _SilentLogger:
    """yt-dlp écrit des URL dans ses messages : rien n'est journalisé."""

    def __init__(self, ydl: YoutubeDL | None = None) -> None:
        pass

    def debug(self, message: str) -> None:
        pass

    def info(self, message: str) -> None:
        pass

    def warning(self, message: str, *, once: bool = False, only_once: bool = False) -> None:
        pass

    def error(self, message: str) -> None:
        pass

    def stdout(self, message: str) -> None:
        pass

    def stderr(self, message: str) -> None:
        pass


def extract_with_ytdlp(url: str, format_selector: str) -> Mapping[str, Any]:
    """Appel réel à YouTube (couvert par les tests de contrat, pas par les tests unitaires)."""
    options: _YoutubeDLOptions = {
        "format": format_selector,
        "logger": _SilentLogger(),
        "quiet": True,
        "no_warnings": True,
        "noplaylist": True,
        # Aucun fichier écrit ; seul `False` coupe le cache (les stubs disent `str | None`).
        "cachedir": False,  # type: ignore[typeddict-item]
    }
    with YoutubeDL(options) as ydl:
        info = ydl.extract_info(url, download=False, ie_key="Youtube")
    return info if isinstance(info, Mapping) else {}


class YtDlpStreamResolver:
    """Implémente `StreamResolver`."""

    def __init__(
        self, extract: Extractor = extract_with_ytdlp, *, clock: Callable[[], float] = time.time
    ) -> None:
        self._extract = extract
        self._clock = clock

    def resolve(self, video_id: VideoId, audio_format: AudioFormat) -> Resolution:
        try:
            info = self._extract(_WATCH_URL + video_id.value, _FORMATS[audio_format])
        except DownloadError as error:
            if any(marker in str(error) for marker in _BLOCKED):
                raise YouTubeBlockedError from None
            if _track_unavailable(error):
                return TrackUnavailable()
            raise YouTubeUnavailableError("yt-dlp could not resolve the stream") from None
        stream = audio_stream_of(info, now=self._clock())
        if stream is None:
            raise YouTubeUnavailableError("Unexpected yt-dlp answer")
        return stream


def _track_unavailable(error: DownloadError) -> bool:
    """Refus de YouTube propre au titre, et non panne réseau."""
    cause = error.exc_info[1] if error.exc_info else None
    if not isinstance(cause, ExtractorError) or not cause.expected:
        return False
    return not isinstance(cause.exc_info[1], network_exceptions)


def audio_stream_of(info: Mapping[str, Any], *, now: float) -> AudioStream | None:
    """Flux audio seul, servi en HTTPS par googlevideo.com ; None si la réponse surprend."""
    url = info.get("url")
    mime_type = _MIME_TYPES.get(str(info.get("ext")))
    headers = info.get("http_headers") or {}
    if not isinstance(url, str) or not _is_stream_url(url) or mime_type is None:
        return None
    if info.get("vcodec") not in (None, "none") or not _all_text(headers):
        return None
    query = parse_qs(urlsplit(url).query)
    size = info.get("filesize") or _first_int(query, "clen")
    if not isinstance(size, int) or size <= 0:
        return None
    expires_at = _first_int(query, "expire")
    return AudioStream(
        url=url,
        headers=dict(headers),
        size=size,
        mime_type=mime_type,
        available_at=float(info.get("available_at") or 0),
        expires_at=now + _DEFAULT_LIFETIME if expires_at is None else float(expires_at),
    )


def _is_stream_url(url: str) -> bool:
    parts = urlsplit(url)
    return parts.scheme == "https" and (parts.hostname or "").endswith(_STREAM_HOST)


def _all_text(headers: object) -> bool:
    return isinstance(headers, Mapping) and all(
        isinstance(key, str) and isinstance(value, str) for key, value in headers.items()
    )


def _first_int(query: Mapping[str, list[str]], name: str) -> int | None:
    values = query.get(name)
    return int(values[0]) if values and values[0].isdigit() else None
