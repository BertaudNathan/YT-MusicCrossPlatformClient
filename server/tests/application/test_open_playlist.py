from tests.fakes import FakePlaylists
from ytmusic_server.application.open_playlist import OpenPlaylist
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import LibraryPlaylist, PlaylistPage

_PAGE = PlaylistPage.of(
    LibraryPlaylist(playlist_id="PLGfGJFH5ltY8", title="X", track_count=0, visibility="public"),
    [],
)


def test_should_open_the_playlist_with_the_token_of_the_account() -> None:
    playlists = FakePlaylists(_PAGE)

    assert OpenPlaylist(playlists)("ya29.t", "PLGfGJFH5ltY8") == _PAGE
    assert playlists.asked == [("ya29.t", "PLGfGJFH5ltY8")]


def test_should_report_an_unknown_playlist_or_a_rejected_token() -> None:
    assert OpenPlaylist(FakePlaylists(CatalogItemNotFound()))("t", "PLx") == CatalogItemNotFound()
    assert OpenPlaylist(FakePlaylists(TokenRejected()))("t", "PLx") == TokenRejected()
