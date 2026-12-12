"""Cas d'usage : suggérer des recherches pendant la saisie (US-SEARCH-02).

Comme la recherche : jeton vérifié d'abord, puis suggestions demandées sans compte (ADR 0010)."""

from ytmusic_server.domain.account import TokenRejected, TokenVerifier
from ytmusic_server.domain.catalog import Catalog, SearchQuery, SuggestOutcome


class SuggestSearches:
    def __init__(self, verifier: TokenVerifier, catalog: Catalog) -> None:
        self._verifier = verifier
        self._catalog = catalog

    def __call__(self, access_token: str, query: SearchQuery, language: str) -> SuggestOutcome:
        if isinstance(self._verifier.verify(access_token), TokenRejected):
            return TokenRejected()
        return self._catalog.suggest(query, language)
