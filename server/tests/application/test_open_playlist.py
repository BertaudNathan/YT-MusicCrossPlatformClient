from tests.application.test_get_library import _RAM, _Credit
from tests.fakes import FakePlaylists
from ytmusic_server.application.open_playlist import OpenPlaylist
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import LibraryPlaylist, PlaylistPage, PlaylistTrack

_PAGE = PlaylistPage.of(
    LibraryPlaylist(playlist_id="PLGfGJFH5ltY8", title="X", track_count=0, visibility="public"),
    [],
)


def test_should_open_the_playlist_with_the_token_of_the_account() -> None:
    playlists = FakePlaylists(_PAGE)

    assert OpenPlaylist(playlists, _Credit({}))("ya29.t", "PLGfGJFH5ltY8") == _PAGE
    assert playlists.asked == [("ya29.t", "PLGfGJFH5ltY8")]


def test_should_report_an_unknown_playlist_or_a_rejected_token() -> None:
    assert (
        OpenPlaylist(FakePlaylists(CatalogItemNotFound()), _Credit({}))("t", "PLx")
        == CatalogItemNotFound()
    )
    assert OpenPlaylist(FakePlaylists(TokenRejected()), _Credit({}))("t", "PLx") == TokenRejected()


def test_should_credit_the_tracks_it_knows() -> None:
    track = PlaylistTrack(video_id="5NV6Rdv1a3I", item_id="UEx1", title="Get Lucky")
    page = PlaylistPage.of(_PAGE.playlist, [track])

    opened = OpenPlaylist(FakePlaylists(page), _Credit({"5NV6Rdv1a3I": _RAM}))("t", "PLx")

    assert isinstance(opened, PlaylistPage)
    assert [t.credits for t in opened.tracks] == [_RAM]
