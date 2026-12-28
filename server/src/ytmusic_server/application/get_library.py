"""Cas d'usage : lire la bibliothèque du compte qui présente un jeton (US-LIBRARY-01), ses
titres aimés crédités de leur album et de leurs artistes (ADR 0027).

Pas de vérification `tokeninfo` préalable : la requête porte le jeton à l'API YouTube Data,
qui ne rend que les données de son propriétaire (ADR 0018)."""

from dataclasses import replace

from ytmusic_server.domain.library import AccountLibrary, Library, LibraryOutcome
from ytmusic_server.domain.track_credits import Crediting


class GetLibrary:
    def __init__(self, library: AccountLibrary, credit: Crediting) -> None:
        self._library = library
        self._credit = credit

    def __call__(self, access_token: str) -> LibraryOutcome:
        library = self._library.library(access_token)
        if not isinstance(library, Library):
            return library
        known = self._credit(track.video_id for track in library.liked_tracks)
        liked = [replace(t, credits=known.get(t.video_id)) for t in library.liked_tracks]
        return Library(library.playlists, tuple(liked))
