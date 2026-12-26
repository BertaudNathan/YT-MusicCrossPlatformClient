"""Bibliothèque du compte : playlists et titres aimés (US-LIBRARY-01), titres d'une playlist
(US-PLAYLIST-06) et titres à aimer ou ne plus aimer (US-LIBRARY-02), avec le jeton de
l'utilisateur par l'API YouTube Data v3 (ADR 0018).

Ce que l'utilisateur écoute et range est une donnée personnelle : jamais journalisée, absente
des `repr`.
"""

import re
from collections.abc import Iterable
from dataclasses import dataclass, field
from typing import Final, Literal, Protocol

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import ArtistCredit, Artwork, CatalogItemNotFound
from ytmusic_server.domain.track_credits import TrackCredits

MAX_PLAYLISTS: Final = 500
MAX_LIKED_TRACKS: Final = 1000
MAX_PLAYLIST_TRACKS: Final = 5000
ITEM_ID: Final = r"^[A-Za-z0-9_.=-]{1,200}$"
_DURATION: Final = re.compile(r"^P(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$")
_TOPIC_SUFFIX: Final = " - Topic"

type Visibility = Literal["public", "unlisted", "private"]


@dataclass(frozen=True, slots=True)
class LibraryPlaylist:
    """Playlist créée ou enregistrée par l'utilisateur."""

    playlist_id: str = field(repr=False)
    title: str = field(repr=False)
    track_count: int
    visibility: Visibility
    artwork: Artwork | None = field(default=None, repr=False)


@dataclass(frozen=True, slots=True)
class LikedTrack:
    """Titre aimé ; l'API YouTube Data ne donne ni album ni identifiant d'artiste : ils
    viennent de YouTube Music (`credits`), quand il les connaît (ADR 0027)."""

    video_id: str = field(repr=False)
    title: str = field(repr=False)
    artist: ArtistCredit | None = field(default=None, repr=False)
    duration_seconds: int | None = None
    artwork: Artwork | None = field(default=None, repr=False)
    credits: TrackCredits | None = field(default=None, repr=False)


@dataclass(frozen=True, slots=True)
class Library:
    """Playlists et titres aimés, du plus récent au plus ancien, en nombre borné."""

    playlists: tuple[LibraryPlaylist, ...] = field(repr=False)
    liked_tracks: tuple[LikedTrack, ...] = field(repr=False)

    @classmethod
    def of(cls, playlists: Iterable[LibraryPlaylist], liked: Iterable[LikedTrack]) -> "Library":
        return cls(tuple(playlists)[:MAX_PLAYLISTS], tuple(liked)[:MAX_LIKED_TRACKS])


type LibraryOutcome = Library | TokenRejected


class AccountLibrary(Protocol):
    """Bibliothèque du propriétaire d'un jeton (implémentée dans l'infrastructure).

    Lève `OAuthUnavailableError` si YouTube est injoignable ou répond de façon inattendue."""

    def library(self, access_token: str) -> LibraryOutcome: ...


@dataclass(frozen=True, slots=True)
class PlaylistTrack:
    """Titre d'une playlist ; comme un titre aimé, album et identifiants d'artiste viennent de
    YouTube Music (`credits`). `item_id` désigne sa ligne : un titre peut y figurer plusieurs
    fois."""

    video_id: str = field(repr=False)
    item_id: str = field(repr=False)
    title: str = field(repr=False)
    artist: ArtistCredit | None = field(default=None, repr=False)
    duration_seconds: int | None = None
    artwork: Artwork | None = field(default=None, repr=False)
    credits: TrackCredits | None = field(default=None, repr=False)


@dataclass(frozen=True, slots=True)
class PlaylistPage:
    """Playlist et ses titres lisibles, dans son ordre, en nombre borné."""

    playlist: LibraryPlaylist
    tracks: tuple[PlaylistTrack, ...] = field(repr=False)
    description: str = field(default="", repr=False)

    @classmethod
    def of(
        cls, playlist: LibraryPlaylist, tracks: Iterable[PlaylistTrack], description: str = ""
    ) -> "PlaylistPage":
        return cls(playlist, tuple(tracks)[:MAX_PLAYLIST_TRACKS], description)


type PlaylistOutcome = PlaylistPage | CatalogItemNotFound | TokenRejected


class AccountPlaylists(Protocol):
    """Playlists que le propriétaire d'un jeton peut voir (implémentées dans l'infrastructure).

    Lève `OAuthUnavailableError` si YouTube est injoignable ou répond de façon inattendue."""

    def playlist(self, access_token: str, playlist_id: str) -> PlaylistOutcome: ...


@dataclass(frozen=True, slots=True)
class Rated:
    """Le titre est aimé, ou ne l'est plus, comme demandé."""


type RatingOutcome = Rated | CatalogItemNotFound | TokenRejected


class AccountRatings(Protocol):
    """Titres aimés du propriétaire d'un jeton, en écriture (implémentés dans l'infrastructure).

    Idempotent. Lève `OAuthUnavailableError` si YouTube est injoignable, refuse pour le moment
    (quota) ou répond de façon inattendue."""

    def rate(self, access_token: str, video_id: str, *, liked: bool) -> RatingOutcome: ...


def seconds_of(raw: str) -> int | None:
    """Durée ISO 8601 de l'API YouTube Data (`PT4M8S`) ; `P0D`, donné aux directs, n'en est
    pas une."""
    match = _DURATION.fullmatch(raw)
    if match is None or raw.endswith(("P", "T")) or raw == "P0D":
        return None
    days, hours, minutes, seconds = (int(part or 0) for part in match.groups())
    return ((days * 24 + hours) * 60 + minutes) * 60 + seconds


def artist_of_channel(channel_title: str) -> ArtistCredit | None:
    """Artiste d'un titre aimé : le nom de sa chaîne, sans le suffixe des chaînes « Topic »
    générées par YouTube Music."""
    # L'espace ajouté devant reconnaît aussi un nom réduit au suffixe.
    name = f" {channel_title.strip()}".removesuffix(_TOPIC_SUFFIX).strip()
    return ArtistCredit(name=name) if name else None
