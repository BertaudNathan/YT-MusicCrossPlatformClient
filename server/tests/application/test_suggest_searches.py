from tests.fakes import FakeCatalog, FakeVerifier
from ytmusic_server.application.suggest_searches import SuggestSearches
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import SearchQuery, SearchSuggestions

_SUGGESTIONS = SearchSuggestions.of(["daft punk"])


def test_should_suggest_once_the_token_is_verified() -> None:
    verifier, catalog = FakeVerifier(), FakeCatalog(suggestions=_SUGGESTIONS)

    outcome = SuggestSearches(verifier, catalog)("ya29.t", SearchQuery("daft"), "fr")

    assert outcome == _SUGGESTIONS
    assert verifier.tokens == ["ya29.t"]
    assert catalog.suggested == [("daft", "fr")]


def test_should_not_suggest_for_a_rejected_token() -> None:
    catalog = FakeCatalog(suggestions=_SUGGESTIONS)

    outcome = SuggestSearches(FakeVerifier(accepted=False), catalog)(
        "ya29.t", SearchQuery("daft"), "en"
    )

    assert outcome == TokenRejected()
    assert catalog.suggested == []
