"""Cas d'usage : rechercher dans le catalogue pour un utilisateur connecté (US-SEARCH-01).

Le jeton est vérifié d'abord (connexion obligatoire) ; la recherche elle-même se fait sans
compte, YouTube Music refusant les jetons OAuth (ADR 0010)."""

from ytmusic_server.domain.account import TokenRejected, TokenVerifier
from ytmusic_server.domain.catalog import Catalog, SearchFilter, SearchOutcome, SearchQuery


class SearchCatalog:
    def __init__(self, verifier: TokenVerifier, catalog: Catalog) -> None:
        self._verifier = verifier
        self._catalog = catalog

    def __call__(
        self, access_token: str, query: SearchQuery, search_filter: SearchFilter, language: str
    ) -> SearchOutcome:
        if isinstance(self._verifier.verify(access_token), TokenRejected):
            return TokenRejected()
        return self._catalog.search(query, search_filter, language)
