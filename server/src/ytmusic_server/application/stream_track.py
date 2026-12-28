"""Cas d'usage : préparer le relais de l'audio d'un titre (US-PLAYER-01, ADR 0011).

Le jeton est vérifié d'abord (connexion obligatoire) ; le flux est résolu sans compte. YouTube
ne sert un flux qu'après la durée de sa publicité d'avant-titre : on attend ce moment avant de
rendre la main, pour que le relais ne reçoive pas de 403. Un titre gardé par le serveur
(US-PLAYER-11) est prêt aussitôt, sans appel à YouTube."""

from collections.abc import Callable

from ytmusic_server.domain.account import TokenRejected, TokenVerifier
from ytmusic_server.domain.audio_cache import AudioCache
from ytmusic_server.domain.streams import (
    AudioFormat,
    AudioStream,
    ByteRange,
    RangeUnsatisfiable,
    StreamOutcome,
    StreamPlan,
    StreamResolver,
    TrackUnavailable,
    VideoId,
)


class StreamTrack:
    def __init__(
        self,
        verifier: TokenVerifier,
        resolver: StreamResolver,
        clock: Callable[[], float],
        sleep: Callable[[float], None],
        cache: AudioCache | None = None,
    ) -> None:
        self._verifier = verifier
        self._resolver = resolver
        self._clock = clock
        self._sleep = sleep
        self._cache = cache

    def __call__(
        self,
        access_token: str,
        video_id: VideoId,
        audio_format: AudioFormat,
        range_header: str | None,
    ) -> StreamOutcome:
        if isinstance(self._verifier.verify(access_token), TokenRejected):
            return TokenRejected()
        kept = None if self._cache is None else self._cache.find(video_id, audio_format)
        stream = kept or self._resolver.resolve(video_id, audio_format)
        if isinstance(stream, TrackUnavailable):
            return stream
        byte_range = ByteRange.of(range_header, size=stream.size)
        if isinstance(byte_range, RangeUnsatisfiable):
            return byte_range
        if isinstance(stream, AudioStream):
            self._wait_for(stream)
        return StreamPlan(stream, byte_range, partial=range_header is not None)

    def _wait_for(self, stream: AudioStream) -> None:
        wait = stream.available_at - self._clock()
        if wait > 0:
            self._sleep(wait)
