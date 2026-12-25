"""Écritures sur les playlists du compte : création (US-PLAYLIST-01), modification et
suppression (US-PLAYLIST-04), image, et titres ajoutés, retirés ou déplacés (US-PLAYLIST-02 et
03), avec le jeton de l'utilisateur par l'API YouTube Data v3 (ADR 0022 à 0025).

Le nom, la description et l'image d'une playlist sont des données personnelles : jamais
journalisés, absents des `repr`, jamais gardés par le serveur."""

from dataclasses import dataclass, field
from typing import Final, Protocol

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import LibraryPlaylist, Visibility

MAX_IMAGE_BYTES: Final = 2 * 1024 * 1024
_SIGNATURES: Final = {"image/png": b"\x89PNG\r\n\x1a\n", "image/jpeg": b"\xff\xd8\xff"}


@dataclass(frozen=True, slots=True)
class PlaylistDraft:
    """Playlist à créer, ou ce qu'elle devient, déjà validée par le contrat (nom, description
    sans balise HTML)."""

    title: str = field(repr=False)
    description: str = field(repr=False)
    visibility: Visibility


@dataclass(frozen=True, slots=True)
class PlaylistRefused:
    """YouTube refuse d'écrire la playlist (nombre maximal atteint, nom refusé, playlist pleine
    triée automatiquement, ou que le compte ne peut pas modifier)."""


@dataclass(frozen=True, slots=True)
class PlaylistEdited:
    """La playlist est modifiée, complétée ou supprimée, comme demandé."""


@dataclass(frozen=True, slots=True)
class ImageSet:
    """L'image de la playlist est enregistrée."""


@dataclass(frozen=True, slots=True)
class ImageRefused:
    """Image refusée : ni PNG ni JPEG annoncé, trop lourde, pas carrée, ou chaîne non autorisée
    par YouTube à personnaliser ses images."""


@dataclass(frozen=True, slots=True)
class PlaylistImage:
    """Image d'une playlist dont les premiers octets confirment le type annoncé (A03)."""

    content: bytes = field(repr=False)
    media_type: str

    @classmethod
    def of(cls, content: bytes, media_type: str) -> "PlaylistImage | ImageRefused":
        signature = _SIGNATURES.get(media_type)
        if signature is None or len(content) > MAX_IMAGE_BYTES:
            return ImageRefused()
        if not content.startswith(signature):
            return ImageRefused()
        return cls(content, media_type)


type CreationOutcome = LibraryPlaylist | PlaylistRefused | TokenRejected
type EditOutcome = PlaylistEdited | PlaylistRefused | CatalogItemNotFound | TokenRejected
type ImageOutcome = ImageSet | ImageRefused | CatalogItemNotFound | TokenRejected


class PlaylistWriter(Protocol):
    """Playlists du propriétaire d'un jeton, en écriture (implémentées dans l'infrastructure).

    Lève `OAuthUnavailableError` si YouTube est injoignable, refuse pour le moment (quota) ou
    répond de façon inattendue."""

    def create(self, access_token: str, draft: PlaylistDraft) -> CreationOutcome: ...

    def update(self, access_token: str, playlist_id: str, draft: PlaylistDraft) -> EditOutcome: ...

    def delete(self, access_token: str, playlist_id: str) -> EditOutcome: ...

    def set_image(
        self, access_token: str, playlist_id: str, image: PlaylistImage
    ) -> ImageOutcome: ...


@dataclass(frozen=True, slots=True)
class PlaylistRow:
    """Ligne d'une playlist : un titre, et l'identifiant de sa ligne s'il est connu, pour
    distinguer ses copies ; sans lui, la première copie."""

    video_id: str = field(repr=False)
    item_id: str | None = field(default=None, repr=False)


class PlaylistTracks(Protocol):
    """Titres des playlists du propriétaire d'un jeton, en écriture (implémentés dans
    l'infrastructure).

    Idempotent. Lève `OAuthUnavailableError` si YouTube est injoignable, refuse pour le moment
    (quota) ou répond de façon inattendue."""

    def add(self, access_token: str, playlist_id: str, video_id: str) -> EditOutcome:
        """Ajoute le titre à la fin de la playlist, sauf s'il y est déjà."""
        ...

    def remove(
        self, access_token: str, playlist_id: str, row: PlaylistRow, *, keep: int
    ) -> EditOutcome:
        """Retire la ligne de la playlist ; si son identifiant n'est pas connu, toutes les
        copies du titre sauf les `keep` premières."""
        ...

    def move(
        self, access_token: str, playlist_id: str, row: PlaylistRow, *, after: PlaylistRow | None
    ) -> EditOutcome:
        """Place la ligne juste après `after`, ou au début ; introuvable si l'une des deux n'est
        plus dans la playlist."""
        ...
