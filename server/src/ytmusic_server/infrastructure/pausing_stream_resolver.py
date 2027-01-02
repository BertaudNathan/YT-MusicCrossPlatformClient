"""Laisse YouTube tranquille quand il bloque le serveur (ADR 0041).

Insister prolonge le blocage : après un refus, plus aucune demande ne part pendant une pause.
Ensuite, une seule demande sert d'essai ; si elle est encore refusée, la pause double."""

import logging
from collections.abc import Callable
from threading import Lock
from typing import Final

from ytmusic_server.domain.streams import (
    AudioFormat,
    Resolution,
    StreamResolver,
    VideoId,
    YouTubeBlockedError,
)

FIRST_PAUSE: Final = 15 * 60.0
LONGEST_PAUSE: Final = 2 * 3600.0
# Temps laissé à l'essai : les autres demandes attendent son résultat.
_TRIAL: Final = 60.0

logger = logging.getLogger(__name__)


class PausingStreamResolver:
    """Implémente `StreamResolver` autour d'un autre résolveur."""

    def __init__(self, inner: StreamResolver, clock: Callable[[], float]) -> None:
        self._inner = inner
        self._clock = clock
        self._pause = 0.0
        self._resumes_at = 0.0
        self._lock = Lock()

    def resolve(self, video_id: VideoId, audio_format: AudioFormat) -> Resolution:
        self._enter()
        try:
            outcome = self._inner.resolve(video_id, audio_format)
        except YouTubeBlockedError:
            raise YouTubeBlockedError(self._block()) from None
        with self._lock:
            self._pause = self._resumes_at = 0.0
        return outcome

    def _enter(self) -> None:
        with self._lock:
            left = self._resumes_at - self._clock()
            if left > 0:
                raise YouTubeBlockedError(left)
            if self._pause:
                self._resumes_at = self._clock() + _TRIAL

    def _block(self) -> float:
        """Commence une pause et rend sa durée ; des refus simultanés n'en font qu'une."""
        with self._lock:
            left = self._resumes_at - self._clock()
            if left > _TRIAL:
                return left
            self._pause = min(self._pause * 2 or FIRST_PAUSE, LONGEST_PAUSE)
            self._resumes_at = self._clock() + self._pause
            logger.warning("YouTube blocks this server: paused for %d min", self._pause // 60)
            return self._pause
