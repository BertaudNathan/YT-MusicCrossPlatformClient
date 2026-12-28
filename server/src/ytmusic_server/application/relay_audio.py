"""Cas d'usage : rendre l'audio d'un titre, gardé par le serveur ou relayé (US-PLAYER-11)."""

from collections.abc import Iterator

from ytmusic_server.domain.audio_cache import AudioCache
from ytmusic_server.domain.streams import (
    AudioFormat,
    AudioStream,
    StreamFetcher,
    StreamPlan,
    VideoId,
)


class RelayAudio:
    def __init__(self, fetcher: StreamFetcher, cache: AudioCache | None = None) -> None:
        self._fetcher = fetcher
        self._cache = cache

    def __call__(
        self, video_id: VideoId, audio_format: AudioFormat, plan: StreamPlan
    ) -> Iterator[bytes]:
        stream, byte_range = plan.stream, plan.byte_range
        if not isinstance(stream, AudioStream):
            assert self._cache is not None  # noqa: S101 — un titre gardé vient du cache
            return self._cache.read(video_id, audio_format, byte_range)
        chunks = self._fetcher.open(stream, byte_range)
        # Une partie de titre n'est jamais gardée : seul un fichier complet est servi ensuite.
        if self._cache is None or byte_range.length != stream.size:
            return chunks
        return self._cache.record(video_id, audio_format, stream, chunks)
