from tests.fakes import FakeCatalog, FakeVerifier
from ytmusic_server.application.search_catalog import SearchCatalog
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import SearchFilter, SearchQuery, SearchResults


def test_should_search_once_the_token_is_verified() -> None:
    verifier, catalog = FakeVerifier(), FakeCatalog(SearchResults(()))

    outcome = SearchCatalog(verifier, catalog)("ya29.t", SearchQuery("x"), SearchFilter.SONGS, "fr")

    assert outcome == SearchResults(())
    assert verifier.tokens == ["ya29.t"]
    assert catalog.searches == [("x", SearchFilter.SONGS, "fr")]


def test_should_not_search_for_a_rejected_token() -> None:
    catalog = FakeCatalog(SearchResults(()))

    outcome = SearchCatalog(FakeVerifier(accepted=False), catalog)(
        "ya29.t", SearchQuery("x"), SearchFilter.ALL, "en"
    )

    assert outcome == TokenRejected()
    assert catalog.searches == []
