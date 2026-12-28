"""Cas d'usage : ouvrir une playlist que le compte qui présente un jeton peut voir
(US-PLAYLIST-06), ses titres crédités de leur album et de leurs artistes (ADR 0027).

Pas de vérification `tokeninfo` préalable : la requête porte le jeton à l'API YouTube Data,
qui ne rend que ce que son propriétaire peut voir (ADR 0018)."""

from dataclasses import replace

from ytmusic_server.domain.library import AccountPlaylists, PlaylistOutcome, PlaylistPage
from ytmusic_server.domain.track_credits import Crediting


class OpenPlaylist:
    def __init__(self, playlists: AccountPlaylists, credit: Crediting) -> None:
        self._playlists = playlists
        self._credit = credit

    def __call__(self, access_token: str, playlist_id: str) -> PlaylistOutcome:
        page = self._playlists.playlist(access_token, playlist_id)
        if not isinstance(page, PlaylistPage):
            return page
        known = self._credit(track.video_id for track in page.tracks)
        tracks = tuple(replace(t, credits=known.get(t.video_id)) for t in page.tracks)
        return replace(page, tracks=tracks)
