"""Résolutions gardées en mémoire : se déplacer dans un titre ne relance pas yt-dlp.

Une entrée par titre, format et débit, sans lien avec le compte qui l'a demandée ; oubliée au bout
d'une heure, avant l'expiration de son URL, ou quand la mémoire est pleine (ADR 0011)."""

from collections import OrderedDict
from collections.abc import Callable
from threading import Lock

from ytmusic_server.domain.streams import (
    AudioFormat,
    AudioStream,
    Resolution,
    StreamResolver,
    VideoId,
)

type _Key = tuple[VideoId, AudioFormat]


class CachedStreamResolver:
    """Implémente `StreamResolver` autour d'un autre résolveur."""

    def __init__(
        self,
        inner: StreamResolver,
        clock: Callable[[], float],
        *,
        lifetime: float,
        margin: float,
        capacity: int,
    ) -> None:
        self._inner = inner
        self._clock = clock
        self._lifetime = lifetime
        self._margin = margin
        self._capacity = capacity
        self._entries: OrderedDict[_Key, tuple[AudioStream, float]] = OrderedDict()
        self._lock = Lock()

    def resolve(self, video_id: VideoId, audio_format: AudioFormat) -> Resolution:
        key = (video_id, audio_format)
        cached = self._fresh(key)
        if cached is not None:
            return cached
        outcome = self._inner.resolve(video_id, audio_format)
        if isinstance(outcome, AudioStream):
            self._keep(key, outcome)
        return outcome

    def _fresh(self, key: _Key) -> AudioStream | None:
        with self._lock:
            entry = self._entries.get(key)
            if entry is None:
                return None
            stream, stale_at = entry
            if self._clock() < stale_at:
                return stream
            del self._entries[key]
            return None

    def _keep(self, key: _Key, stream: AudioStream) -> None:
        stale_at = min(self._clock() + self._lifetime, stream.expires_at - self._margin)
        with self._lock:
            self._entries[key] = (stream, stale_at)
            self._entries.move_to_end(key)
            while len(self._entries) > self._capacity:
                self._entries.popitem(last=False)
