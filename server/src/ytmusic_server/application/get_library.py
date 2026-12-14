"""Cas d'usage : lire la bibliothèque du compte qui présente un jeton (US-LIBRARY-01).

Pas de vérification `tokeninfo` préalable : la requête porte le jeton à l'API YouTube Data,
qui ne rend que les données de son propriétaire (ADR 0018)."""

from ytmusic_server.domain.library import AccountLibrary, LibraryOutcome


class GetLibrary:
    def __init__(self, library: AccountLibrary) -> None:
        self._library = library

    def __call__(self, access_token: str) -> LibraryOutcome:
        return self._library.library(access_token)
