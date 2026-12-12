from typing import Any

from tests.infrastructure import ytmusic_samples as raw
from ytmusic_server.domain.catalog import (
    AlbumPage,
    AlbumResult,
    AlbumTrack,
    ArtistCredit,
    ArtistPage,
    Artwork,
    TrackResult,
)
from ytmusic_server.infrastructure.ytmusic_pages import parse_album, parse_artist

_DAFT_PUNK = ArtistCredit(name="Daft Punk", artist_id="UCRr1xG_2WIDs18a6cIiCxeA")
_RAM = "MPREb_K8qWMWVqXGi"


def test_should_read_an_album_and_its_available_tracks_in_order() -> None:
    assert parse_album(raw.ALBUM_PAGE, _RAM) == AlbumPage(
        album_id=_RAM,
        title="Random Access Memories",
        artists=(_DAFT_PUNK,),
        year=2013,
        artwork=Artwork(raw.LARGE_THUMB),
        tracks=(
            AlbumTrack(
                video_id="IluRBvnYMoY",
                title="Give Life Back to Music",
                artists=(_DAFT_PUNK,),
                track_number=1,
                duration_seconds=276,
            ),
            AlbumTrack(
                video_id="5NV6Rdv1a3I",
                title="Get Lucky",
                track_number=3,
                duration_seconds=369,
                explicit=True,
            ),
        ),
    )


def test_should_not_read_an_album_without_title() -> None:
    assert parse_album({**raw.ALBUM_PAGE, "title": ""}, _RAM) is None


def test_should_read_an_artist_with_songs_albums_and_singles() -> None:
    page = parse_artist(raw.ARTIST_PAGE, "UCRr1xG_2WIDs18a6cIiCxeA")

    assert page is not None
    assert (page.name, page.description) == ("Daft Punk", "French electronic music duo.")
    assert page.artwork == Artwork("https://lh3.googleusercontent.com/a=w1080-h1080-p-l90-rj")
    assert [track.title for track in page.top_tracks] == [
        "Instant Crush (feat. Julian Casablancas)"
    ]
    assert isinstance(page.top_tracks[0], TrackResult)
    assert page.top_tracks[0].type == "song"
    assert page.top_tracks[0].album_id == "MPREb_K8qWMWVqXGi"
    assert page.albums == (
        AlbumResult(
            album_id=_RAM,
            title="Random Access Memories",
            year=2013,
            artwork=Artwork(raw.LARGE_THUMB),
        ),
    )
    assert [single.title for single in page.singles] == ["GLBTM"]


def test_should_tell_an_official_video_from_a_song() -> None:
    songs = {"results": [{**raw.SONG, "videoType": "MUSIC_VIDEO_TYPE_OMV"}]}

    page = parse_artist({**raw.ARTIST_PAGE, "songs": songs}, "UCRr1xG_2WIDs18a6cIiCxeA")

    assert page is not None
    assert page.top_tracks[0].type == "video"


def test_should_read_an_artist_without_sections_or_description() -> None:
    bare: dict[str, Any] = {"name": "Unknown Artist"}

    page = parse_artist(bare, "UCRr1xG_2WIDs18a6cIiCxeA")

    assert page == ArtistPage(artist_id="UCRr1xG_2WIDs18a6cIiCxeA", name="Unknown Artist")


def test_should_cut_a_long_description() -> None:
    page = parse_artist({**raw.ARTIST_PAGE, "description": "x" * 6000}, "UC" + "a" * 22)

    assert page is not None
    assert page.description is not None
    assert len(page.description) == 5000
