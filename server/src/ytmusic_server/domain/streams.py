"""Audio des titres, résolu et relayé par le serveur (US-PLAYER-01, ADR 0011).

L'URL d'un flux et les en-têtes qui l'accompagnent ne doivent jamais être journalisés :
absents des `repr`.
"""

import re
from collections.abc import Iterator, Mapping
from dataclasses import dataclass, field
from enum import StrEnum
from typing import Final, Protocol

from ytmusic_server.domain.account import TokenRejected

_VIDEO_ID: Final = re.compile(r"[A-Za-z0-9_-]{11}")
_RANGE: Final = re.compile(r"bytes=(\d*)-(\d*)")


class AudioContainer(StrEnum):
    """`webm` : Opus, meilleur débit ; `mp4` : AAC, seul lu par iOS et macOS."""

    WEBM = "webm"
    MP4 = "mp4"


class AudioQuality(StrEnum):
    """Débit voulu (US-PLAYER-05) : `low` ~50 kbit/s, `normal` ~70 kbit/s en Opus, `high` le
    meilleur servi. En AAC, YouTube ne sert souvent que 128 kbit/s : `normal` et `high` y
    reviennent au même, `low` prend plus bas quand il existe."""

    LOW = "low"
    NORMAL = "normal"
    HIGH = "high"


@dataclass(frozen=True, slots=True)
class AudioFormat:
    """Format et débit demandés pour un titre."""

    container: AudioContainer
    quality: AudioQuality = AudioQuality.HIGH


@dataclass(frozen=True, slots=True)
class VideoId:
    """Identifiant d'une vidéo YouTube : 11 caractères `[A-Za-z0-9_-]`."""

    value: str

    @classmethod
    def of(cls, raw: str) -> "VideoId | None":
        return cls(raw) if _VIDEO_ID.fullmatch(raw) else None


@dataclass(frozen=True, slots=True)
class AudioStream:
    """Flux audio résolu, lisible depuis `available_at` jusqu'à `expires_at` (secondes UNIX)."""

    url: str = field(repr=False)
    headers: Mapping[str, str] = field(repr=False)
    size: int
    mime_type: str
    available_at: float
    expires_at: float


@dataclass(frozen=True, slots=True)
class KeptAudio:
    """Audio complet d'un titre, gardé par le serveur (US-PLAYER-11)."""

    size: int
    mime_type: str


@dataclass(frozen=True, slots=True)
class TrackUnavailable:
    """Titre inexistant, retiré, bloqué ou sans flux audio."""


@dataclass(frozen=True, slots=True)
class RangeUnsatisfiable:
    """Plage demandée hors du fichier, de `size` octets."""

    size: int


@dataclass(frozen=True, slots=True)
class ByteRange:
    """Plage d'octets, bornes incluses."""

    start: int
    end: int

    @classmethod
    def of(cls, header: str | None, *, size: int) -> "ByteRange | RangeUnsatisfiable":
        """Lit un en-tête `Range` (RFC 9110) ; sans en-tête, le fichier entier."""
        whole = cls(0, size - 1)
        match = None if header is None else _RANGE.fullmatch(header)
        if match is None:
            return whole
        first, last = match.groups()
        if not first:
            return cls._suffix(int(last or 0), size)
        start = int(first)
        end = size - 1 if not last else min(int(last), size - 1)
        if start >= size:
            return RangeUnsatisfiable(size)
        return whole if end < start else cls(start, end)

    @classmethod
    def _suffix(cls, length: int, size: int) -> "ByteRange | RangeUnsatisfiable":
        if length == 0:
            return RangeUnsatisfiable(size)
        return cls(max(size - length, 0), size - 1)

    @property
    def length(self) -> int:
        return self.end - self.start + 1

    def split(self, chunk: int) -> tuple["ByteRange", ...]:
        """Morceaux de `chunk` octets au plus, dans l'ordre."""
        return tuple(
            ByteRange(start, min(start + chunk - 1, self.end))
            for start in range(self.start, self.end + 1, chunk)
        )


class YouTubeUnavailableError(Exception):
    """YouTube injoignable ou réponse inattendue : panne technique, pas un titre indisponible."""


class YouTubeBlockedError(YouTubeUnavailableError):
    """YouTube refuse ce serveur, qui lui a trop demandé : tous les titres échoueraient. Attendre
    `retry_after` secondes avant de redemander (ADR 0041)."""

    def __init__(self, retry_after: float = 0) -> None:
        super().__init__("YouTube blocks this server")
        self.retry_after = retry_after


type Resolution = AudioStream | TrackUnavailable


class StreamResolver(Protocol):
    """Trouve le flux audio d'un titre. Lève `YouTubeUnavailableError` en cas de panne,
    `YouTubeBlockedError` s'il refuse le serveur."""

    def resolve(self, video_id: VideoId, audio_format: AudioFormat) -> Resolution: ...


class StreamFetcher(Protocol):
    """Relaie les octets d'un flux. Lève `YouTubeUnavailableError` si le premier morceau
    est refusé ; une panne en cours de route interrompt l'itération."""

    def open(self, stream: AudioStream, byte_range: ByteRange) -> Iterator[bytes]: ...


@dataclass(frozen=True, slots=True)
class StreamPlan:
    """Ce qu'il faut rendre : `partial` si le client a demandé une plage."""

    stream: AudioStream | KeptAudio
    byte_range: ByteRange
    partial: bool


type StreamOutcome = StreamPlan | TokenRejected | TrackUnavailable | RangeUnsatisfiable
