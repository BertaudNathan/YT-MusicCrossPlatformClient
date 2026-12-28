"""Audio des titres déjà lus, gardé par un serveur privé (US-PLAYER-11, ADR 0033).

Sans lien avec un compte : un titre est gardé par vidéo, format et qualité."""

from collections.abc import Iterator
from typing import Protocol

from ytmusic_server.domain.streams import (
    AudioFormat,
    AudioStream,
    ByteRange,
    KeptAudio,
    VideoId,
)


class AudioCache(Protocol):
    """Aucune panne du cache n'empêche de relayer un titre."""

    def find(self, video_id: VideoId, audio_format: AudioFormat) -> KeptAudio | None:
        """Titre gardé, complet et intact ; ne compte pas comme une lecture."""
        ...

    def read(
        self, video_id: VideoId, audio_format: AudioFormat, byte_range: ByteRange
    ) -> Iterator[bytes]:
        """Octets d'un titre trouvé par `find`, qui devient le dernier lu. Lève
        `YouTubeUnavailableError` s'il a disparu entre-temps : le client redemande."""
        ...

    def record(
        self,
        video_id: VideoId,
        audio_format: AudioFormat,
        stream: AudioStream,
        chunks: Iterator[bytes],
    ) -> Iterator[bytes]:
        """Rend `chunks`, le fichier entier de `stream`, en le gardant s'il y a la place."""
        ...
