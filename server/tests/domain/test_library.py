import pytest

from ytmusic_server.domain.catalog import ArtistCredit
from ytmusic_server.domain.library import (
    MAX_LIKED_TRACKS,
    MAX_PLAYLIST_TRACKS,
    MAX_PLAYLISTS,
    Library,
    LibraryPlaylist,
    LikedTrack,
    PlaylistPage,
    PlaylistTrack,
    artist_of_channel,
    seconds_of,
)


@pytest.mark.parametrize(
    ("raw", "seconds"),
    [
        ("PT4M8S", 248),
        ("PT1H2M3S", 3723),
        ("PT45S", 45),
        ("PT3M", 180),
        ("P1DT1S", 86401),
        ("PT0S", 0),
    ],
)
def test_should_read_an_iso_8601_duration(raw: str, seconds: int) -> None:
    assert seconds_of(raw) == seconds


@pytest.mark.parametrize("raw", ["", "P", "PT", "4M8S", "PT4X", "P0D", "PT-1S", "PT1.5S"])
def test_should_ignore_an_unreadable_duration(raw: str) -> None:
    assert seconds_of(raw) is None


@pytest.mark.parametrize(
    ("channel", "credit"),
    [
        ("Daft Punk - Topic", ArtistCredit(name="Daft Punk")),
        ("DaftPunkVEVO", ArtistCredit(name="DaftPunkVEVO")),
        ("  Justice  ", ArtistCredit(name="Justice")),
    ],
)
def test_should_name_the_artist_after_the_channel(channel: str, credit: ArtistCredit) -> None:
    assert artist_of_channel(channel) == credit


@pytest.mark.parametrize("channel", ["", "   ", " - Topic"])
def test_should_credit_no_artist_for_an_empty_channel_name(channel: str) -> None:
    assert artist_of_channel(channel) is None


def test_should_keep_at_most_the_documented_number_of_items() -> None:
    playlist = LibraryPlaylist(
        playlist_id="PLGfGJFH5ltY8", title="Pour courir", track_count=1, visibility="private"
    )
    track = LikedTrack(video_id="5NV6Rdv1a3I", title="Get Lucky")

    library = Library.of([playlist] * (MAX_PLAYLISTS + 1), [track] * (MAX_LIKED_TRACKS + 1))

    assert len(library.playlists) == MAX_PLAYLISTS
    assert len(library.liked_tracks) == MAX_LIKED_TRACKS


def test_should_hide_the_library_content_when_printed() -> None:
    playlist = LibraryPlaylist(
        playlist_id="PLGfGJFH5ltY8", title="Pour courir", track_count=1, visibility="private"
    )
    track = LikedTrack(video_id="5NV6Rdv1a3I", title="Get Lucky")

    printed = repr(Library.of([playlist], [track]))

    assert "Pour courir" not in printed
    assert "Get Lucky" not in printed
    assert "5NV6Rdv1a3I" not in printed


def test_should_keep_at_most_a_thousand_tracks_of_a_playlist() -> None:
    playlist = LibraryPlaylist(
        playlist_id="PLGfGJFH5ltY8", title="Tout", track_count=1500, visibility="public"
    )
    tracks = [
        PlaylistTrack(video_id="5NV6Rdv1a3I", item_id="a", title=f"T{index}")
        for index in range(MAX_PLAYLIST_TRACKS + 1)
    ]

    page = PlaylistPage.of(playlist, tracks)

    assert len(page.tracks) == MAX_PLAYLIST_TRACKS == 5000
    assert page.playlist.track_count == 1500


def test_should_hide_the_titles_of_a_playlist_from_its_repr() -> None:
    playlist = LibraryPlaylist(
        playlist_id="PLGfGJFH5ltY8", title="Pour courir", track_count=1, visibility="private"
    )
    page = PlaylistPage.of(
        playlist,
        [PlaylistTrack(video_id="5NV6Rdv1a3I", item_id="a", title="Get Lucky")],
    )

    assert "Pour courir" not in repr(page)
    assert "Get Lucky" not in repr(page)
