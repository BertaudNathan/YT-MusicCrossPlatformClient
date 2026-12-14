"""Cas d'usage : ouvrir une playlist que le compte qui présente un jeton peut voir
(US-PLAYLIST-06).

Pas de vérification `tokeninfo` préalable : la requête porte le jeton à l'API YouTube Data,
qui ne rend que ce que son propriétaire peut voir (ADR 0018)."""

from ytmusic_server.domain.library import AccountPlaylists, PlaylistOutcome


class OpenPlaylist:
    def __init__(self, playlists: AccountPlaylists) -> None:
        self._playlists = playlists

    def __call__(self, access_token: str, playlist_id: str) -> PlaylistOutcome:
        return self._playlists.playlist(access_token, playlist_id)
