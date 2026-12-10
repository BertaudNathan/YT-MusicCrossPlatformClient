"""Cas d'usage : préparer le relais de l'audio d'un titre (US-PLAYER-01, ADR 0011).

Le jeton est vérifié d'abord (connexion obligatoire) ; le flux est résolu sans compte. YouTube
ne sert un flux qu'après la durée de sa publicité d'avant-titre : on attend ce moment avant de
rendre la main, pour que le relais ne reçoive pas de 403."""

from collections.abc import Callable

from ytmusic_server.domain.account import TokenRejected, TokenVerifier
from ytmusic_server.domain.streams import (
    AudioContainer,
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
    ) -> None:
        self._verifier = verifier
        self._resolver = resolver
        self._clock = clock
        self._sleep = sleep

    def __call__(
        self,
        access_token: str,
        video_id: VideoId,
        container: AudioContainer,
        range_header: str | None,
    ) -> StreamOutcome:
        if isinstance(self._verifier.verify(access_token), TokenRejected):
            return TokenRejected()
        stream = self._resolver.resolve(video_id, container)
        if isinstance(stream, TrackUnavailable):
            return stream
        byte_range = ByteRange.of(range_header, size=stream.size)
        if isinstance(byte_range, RangeUnsatisfiable):
            return byte_range
        wait = stream.available_at - self._clock()
        if wait > 0:
            self._sleep(wait)
        return StreamPlan(stream, byte_range, partial=range_header is not None)
