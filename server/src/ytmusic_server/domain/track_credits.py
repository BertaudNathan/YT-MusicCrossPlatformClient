"""Album et artistes d'un titre, avec leur photo, que l'API YouTube Data ne donne pas : lus dans
YouTube Music pour les titres aimés et ceux des playlists, sans compte (ADR 0027).

Données du catalogue public, sans lien avec le compte qui les a demandées ; absentes des
`repr`, comme les titres eux-mêmes."""

from collections.abc import Callable, Iterable, Mapping
from dataclasses import dataclass, field
from typing import Protocol

from ytmusic_server.domain.catalog import ArtistCredit, Artwork


@dataclass(frozen=True, slots=True)
class TrackCredits:
    """Artistes crédités et album d'un titre ; un clip n'a pas d'album."""

    artists: tuple[ArtistCredit, ...] = field(default=(), repr=False)
    album_title: str | None = field(default=None, repr=False)
    album_id: str | None = field(default=None, repr=False)


class TrackCreditsSource(Protocol):
    """Crédits d'un titre (implémentés dans l'infrastructure).

    Lève `OAuthUnavailableError` si YouTube Music est injoignable ou refuse la requête."""

    def credits(self, video_id: str) -> TrackCredits: ...


class ArtistPortraitSource(Protocol):
    """Photo d'un artiste (implémentée dans l'infrastructure), `None` s'il n'en a pas.

    Lève `OAuthUnavailableError` si YouTube Music est injoignable ou refuse la requête."""

    def portrait(self, artist_id: str) -> Artwork | None: ...


type Lookup[V] = Callable[[Iterable[str]], Mapping[str, V]]
"""Valeurs connues, par clé ; une clé inconnue en est absente."""

type Crediting = Callable[[Iterable[str]], Mapping[str, TrackCredits]]
"""Crédits connus de titres, par `video_id` ; un titre inconnu en est absent."""
