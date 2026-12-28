import pytest

from ytmusic_server.domain.catalog import (
    MAX_SUGGESTIONS,
    Artwork,
    SearchFilter,
    SearchQuery,
    SearchSuggestions,
)


@pytest.mark.parametrize(
    "url",
    [
        "https://lh3.googleusercontent.com/abc=w120-h120",
        "https://yt3.googleusercontent.com/abc=w60-h60-l90-rj",
        "https://i.ytimg.com/vi/4whD6uAryMs/hqdefault.jpg?sqp=x",
        "https://yt3.ggpht.com/abc=s192",
    ],
)
def test_should_keep_artwork_served_by_google(url: str) -> None:
    artwork = Artwork.of(url)

    assert artwork is not None
    assert artwork.url == url


@pytest.mark.parametrize(
    "url",
    [
        "http://lh3.googleusercontent.com/abc",
        "https://googleusercontent.com.evil.example/abc",
        "https://evil.example/?x=googleusercontent.com",
        "https://user@lh3.googleusercontent.com/abc",
        "https://lh3.googleusercontent.com:8443/abc",
        "javascript:alert(1)",
        "",
        "https://lh3.googleusercontent.com/" + "a" * 2048,
    ],
)
def test_should_drop_artwork_from_anywhere_else(url: str) -> None:
    assert Artwork.of(url) is None


@pytest.mark.parametrize("raw", ["daft punk", "  Daft  Punk  ", "Beyoncé", "AC/DC"])
def test_should_accept_a_printable_query_and_trim_it(raw: str) -> None:
    query = SearchQuery.of(raw)

    assert query is not None
    assert query.text == raw.strip()


@pytest.mark.parametrize("raw", ["", "   ", "a\x00b", "tab\there", "x" * 201])
def test_should_refuse_an_empty_control_or_overlong_query(raw: str) -> None:
    assert SearchQuery.of(raw) is None


def test_should_not_reveal_the_query_in_its_representation() -> None:
    query = SearchQuery.of("my secret search")

    assert "secret" not in repr(query)


def test_should_list_the_supported_filters() -> None:
    assert [f.value for f in SearchFilter] == [
        "all",
        "songs",
        "videos",
        "albums",
        "artists",
        "playlists",
    ]


def test_should_keep_suggestions_in_order_without_repeats_or_invalid_text() -> None:
    raw = ["daft punk", " Daft Punk ", "", "a\x00b", "x" * 201, "daft punk get lucky"]

    suggestions = SearchSuggestions.of(raw)

    assert [query.text for query in suggestions.items] == ["daft punk", "daft punk get lucky"]


def test_should_keep_ten_suggestions_at_most() -> None:
    suggestions = SearchSuggestions.of(f"daft {n}" for n in range(15))

    assert len(suggestions.items) == MAX_SUGGESTIONS


def test_should_not_reveal_the_suggestions_in_logs() -> None:
    assert "lucky" not in repr(SearchSuggestions.of(["get lucky"]))
