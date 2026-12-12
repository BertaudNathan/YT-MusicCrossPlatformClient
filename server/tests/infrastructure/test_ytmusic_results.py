from typing import Any

import pytest

from tests.infrastructure import ytmusic_samples as raw
from ytmusic_server.domain.catalog import (
    AlbumResult,
    ArtistCredit,
    ArtistResult,
    Artwork,
    PlaylistResult,
    TrackResult,
)
from ytmusic_server.infrastructure.ytmusic_results import parse_results

_DAFT_PUNK = ArtistCredit(name="Daft Punk", artist_id="UCRr1xG_2WIDs18a6cIiCxeA")


def test_should_read_a_song_with_its_largest_artwork() -> None:
    assert parse_results([raw.SONG]) == (
        TrackResult(
            video_id="khnokW3Mw24",
            title="Instant Crush (feat. Julian Casablancas)",
            type="song",
            artists=(_DAFT_PUNK, ArtistCredit(name="Julian Casablancas")),
            album_title="Random Access Memories",
            album_id="MPREb_K8qWMWVqXGi",
            duration_seconds=338,
            artwork=Artwork(raw.LARGE_THUMB),
        ),
    )


def test_should_keep_a_song_whose_album_id_is_malformed() -> None:
    song = {**raw.SONG, "album": {"name": "RAM", "id": "not an id"}}

    (track,) = parse_results([song])

    assert isinstance(track, TrackResult)
    assert (track.album_title, track.album_id) == ("RAM", None)


def test_should_read_a_video_without_duration() -> None:
    (video,) = parse_results([raw.VIDEO])

    assert isinstance(video, TrackResult)
    assert (video.type, video.duration_seconds, video.album_title) == ("video", None, None)


def test_should_read_an_album_with_its_year() -> None:
    assert parse_results([raw.ALBUM]) == (
        AlbumResult(
            album_id="MPREb_K8qWMWVqXGi",
            title="Random Access Memories",
            artists=(_DAFT_PUNK,),
            year=2013,
            explicit=True,
            artwork=Artwork(raw.LARGE_THUMB),
        ),
    )


@pytest.mark.parametrize("artist", [raw.ARTIST, raw.TOP_ARTIST])
def test_should_read_an_artist_as_listed_or_as_top_result(artist: dict[str, Any]) -> None:
    assert parse_results([artist]) == (
        ArtistResult(
            artist_id="UCRr1xG_2WIDs18a6cIiCxeA", name="Daft Punk", artwork=Artwork(raw.LARGE_THUMB)
        ),
    )


def test_should_read_a_playlist_id_without_its_browse_prefix() -> None:
    (playlist,) = parse_results([raw.PLAYLIST])

    assert playlist == PlaylistResult(
        playlist_id="PLGfGJFH5ltY8",
        title="daft punk",
        author="Rośliniarz",
        artwork=Artwork("https://yt3.googleusercontent.com/RhINfh6=s1080"),
    )


def test_should_keep_the_order_and_skip_podcasts() -> None:
    results = parse_results([raw.TOP_ARTIST, raw.EPISODE, raw.SONG, raw.ALBUM])

    assert [type(r) for r in results] == [ArtistResult, TrackResult, AlbumResult]


@pytest.mark.parametrize(
    "broken",
    [
        {**raw.SONG, "videoId": "../../etc"},
        {**raw.SONG, "videoId": None},
        {**raw.SONG, "title": ""},
        {**raw.ALBUM, "browseId": "UCnotAnAlbum"},
        {**raw.ARTIST, "browseId": "MPREb_notAnArtist"},
        {**raw.PLAYLIST, "browseId": "VL<script>"},
        {"resultType": "song"},
        "not a dict",
    ],
)
def test_should_skip_a_result_with_a_missing_or_malformed_field(broken: object) -> None:
    assert parse_results([broken]) == ()


@pytest.mark.parametrize(
    ("served", "asked"),
    [
        ("https://lh3.googleusercontent.com/a1B=w120-h120-l90-rj", "=w1080-h1080-l90-rj"),
        ("https://lh3.googleusercontent.com/a1B=w60-h60-s-l90-rj", "=w1080-h1080-s-l90-rj"),
        ("https://yt3.ggpht.com/a1B=s88-c-k-c0x00ffffff-no-rj", "=s1080-c-k-c0x00ffffff-no-rj"),
    ],
)
def test_should_ask_google_for_a_sharp_artwork(served: str, asked: str) -> None:
    song = {**raw.SONG, "thumbnails": [{"url": served, "width": 60}]}

    (track,) = parse_results([song])

    assert isinstance(track, TrackResult)
    assert track.artwork == Artwork(served.split("=", maxsplit=1)[0] + asked)


def test_should_keep_a_video_frame_as_served() -> None:
    (video,) = parse_results([raw.VIDEO])

    assert isinstance(video, TrackResult)
    assert video.artwork == Artwork("https://i.ytimg.com/vi/4whD6uAryMs/hqdefault.jpg")


def test_should_drop_an_artwork_hosted_elsewhere() -> None:
    song = {**raw.SONG, "thumbnails": [{"url": "https://evil.example/x.jpg", "width": 60}]}

    (track,) = parse_results([song])

    assert isinstance(track, TrackResult)
    assert track.artwork is None


def test_should_ignore_a_year_that_is_not_a_number() -> None:
    (album,) = parse_results([{**raw.ALBUM, "year": "Single"}])

    assert isinstance(album, AlbumResult)
    assert album.year is None
