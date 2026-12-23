"""Cas d'usage : créer une playlist pour le compte qui présente un jeton (US-PLAYLIST-01).

L'app rejoue la création depuis sa file d'envoi : une réponse perdue ne doit pas créer deux
playlists. La clé d'idempotence choisie par l'app est donc retenue, en mémoire, avec
l'identifiant de la playlist créée, 24 heures et en nombre borné (ADR 0022). Un redémarrage
du serveur l'oublie : seul cas où un rejeu peut créer un doublon."""

from collections import OrderedDict
from collections.abc import Callable
from typing import Final

from ytmusic_server.domain.library import LibraryPlaylist
from ytmusic_server.domain.playlist_edits import CreationOutcome, PlaylistDraft, PlaylistWriter

_KEPT_SECONDS: Final = 24 * 3600
_MAX_KEYS: Final = 10_000


class CreatePlaylist:
    def __init__(
        self,
        writer: PlaylistWriter,
        clock: Callable[[], float],
        *,
        max_keys: int = _MAX_KEYS,
    ) -> None:
        self._writer = writer
        self._clock = clock
        self._max_keys = max_keys
        self._created: OrderedDict[str, tuple[float, LibraryPlaylist]] = OrderedDict()

    def __call__(self, access_token: str, key: str, draft: PlaylistDraft) -> CreationOutcome:
        known = self._known(key)
        if known is not None:
            return known
        outcome = self._writer.create(access_token, draft)
        if isinstance(outcome, LibraryPlaylist):
            self._remember(key, outcome)
        return outcome

    def _known(self, key: str) -> LibraryPlaylist | None:
        entry = self._created.get(key)
        if entry is None:
            return None
        expires_at, playlist = entry
        if self._clock() > expires_at:
            del self._created[key]
            return None
        return playlist

    def _remember(self, key: str, playlist: LibraryPlaylist) -> None:
        self._created[key] = (self._clock() + _KEPT_SECONDS, playlist)
        while len(self._created) > self._max_keys:
            self._created.popitem(last=False)
