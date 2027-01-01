"""Radio d'un titre ou d'un artiste : des titres proches, choisis par YouTube Music
(US-HOME-02)."""

from collections.abc import Iterable
from dataclasses import dataclass
from typing import Final, Protocol

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound, TrackResult

MAX_RADIO_TRACKS: Final = 50


@dataclass(frozen=True, slots=True)
class Radio:
    """Titres dans l'ordre de lecture ; la radio d'un titre commence par lui."""

    tracks: tuple[TrackResult, ...]

    @classmethod
    def of(cls, tracks: Iterable[TrackResult]) -> "Radio | None":
        """Chaque titre une fois, 50 au plus ; `None` sans aucun titre."""
        kept: dict[str, TrackResult] = {}
        for track in tracks:
            if len(kept) < MAX_RADIO_TRACKS:
                kept.setdefault(track.video_id, track)
        return cls(tuple(kept.values())) if kept else None


type RadioLookup = Radio | CatalogItemNotFound
type RadioOutcome = RadioLookup | TokenRejected


class RadioSource(Protocol):
    """Radios publiques, demandées sans compte (ADR 0010 ; implémenté dans l'infrastructure).

    Lève `OAuthUnavailableError` si YouTube Music est injoignable."""

    def of_track(self, video_id: str, language: str) -> RadioLookup: ...

    def of_artist(self, artist_id: str, language: str) -> RadioLookup: ...
