"""Titres aimés de YouTube Music, lus dans la playlist `LM` (ADR 0031)."""

from typing import Any

import pytest

from tests.infrastructure.youtube_data_fake import FakeGoogle, Pages
from ytmusic_server.domain.catalog import ArtistCredit, Artwork
from ytmusic_server.domain.library import Library, LikedTrack

_ART = "https://i.ytimg.com/vi/5NV6Rdv1a3I/maxresdefault.jpg"
_SONG: dict[str, Any] = {
    "id": "5NV6Rdv1a3I",
    "snippet": {"title": "Get Lucky", "channelTitle": "Daft Punk - Topic", "categoryId": "10"},
    "contentDetails": {"duration": "PT4M8S"},
}
_VLOG: dict[str, Any] = {
    "id": "aaaaaaaaaaa",
    "snippet": {"title": "Vlog", "channelTitle": "Léa", "categoryId": "22"},
    "contentDetails": {"duration": "PT10M"},
}
_LIKED_SONG: dict[str, Any] = {
    "id": "UExMTS5HZXRMdWNreQ",
    "snippet": {
        "title": "Get Lucky",
        "videoOwnerChannelTitle": "Daft Punk - Topic",
        "thumbnails": {"high": {"url": _ART}},
    },
    "contentDetails": {"videoId": "5NV6Rdv1a3I"},
}
_LIKED_CLIP: dict[str, Any] = {
    "id": "UExMTS5DbGlw",
    "snippet": {"title": "One More Time (clip)", "videoOwnerChannelTitle": "Daft Punk"},
    "contentDetails": {"videoId": "FGBhQbmPwH8"},
}
_DURATIONS: dict[str, Any] = {
    "items": [
        {"id": "5NV6Rdv1a3I", "contentDetails": {"duration": "PT4M8S"}},
        {"id": "FGBhQbmPwH8", "contentDetails": {"duration": "PT5M20S"}},
    ]
}


def test_should_read_the_liked_songs_of_youtube_music() -> None:
    google = FakeGoogle(
        {
            "playlists": [{"items": []}],
            "playlistItems": [{"items": [_LIKED_SONG, _LIKED_CLIP]}],
            "videos": [_DURATIONS],
        }
    )

    library = google.library().library("ya29.access")

    # Toute la playlist « J'aime » de YouTube Music, quelle que soit la catégorie YouTube.
    assert isinstance(library, Library)
    assert library.liked_tracks == (
        LikedTrack(
            video_id="5NV6Rdv1a3I",
            title="Get Lucky",
            artist=ArtistCredit(name="Daft Punk"),
            duration_seconds=248,
            artwork=Artwork(_ART),
        ),
        LikedTrack(
            video_id="FGBhQbmPwH8",
            title="One More Time (clip)",
            artist=ArtistCredit(name="Daft Punk"),
            duration_seconds=320,
        ),
    )
    assert not google.asked("videos", myRating="like")
    assert google.asked("videos", id="5NV6Rdv1a3I,FGBhQbmPwH8")


def test_should_omit_a_liked_song_youtube_no_longer_serves() -> None:
    google = FakeGoogle(
        {
            "playlists": [{"items": []}],
            "playlistItems": [{"items": [_LIKED_CLIP, _LIKED_SONG]}],
            "videos": [{"items": [_DURATIONS["items"][0]]}],
        }
    )

    library = google.library().library("ya29.access")

    assert isinstance(library, Library)
    assert [t.video_id for t in library.liked_tracks] == ["5NV6Rdv1a3I"]


def test_should_read_up_to_5000_liked_songs() -> None:
    endless = [{"items": [_LIKED_SONG], "nextPageToken": str(index + 1)} for index in range(120)]
    google = FakeGoogle(
        {"playlists": [{"items": []}], "playlistItems": endless, "videos": [_DURATIONS]}
    )

    google.library().library("ya29.access")

    assert len(google.asked("playlistItems", playlistId="LM")) == 100


@pytest.mark.parametrize(
    ("pages", "missing"),
    [
        ({"playlistItems": [{"items": []}]}, frozenset()),
        ({}, frozenset({"playlistItems"})),
    ],
)
def test_should_fall_back_on_the_liked_music_without_youtube_music(
    pages: Pages, missing: frozenset[str]
) -> None:
    google = FakeGoogle(
        {"playlists": [{"items": []}], "videos": [{"items": [_VLOG, _SONG]}], **pages},
        missing=missing,
    )

    library = google.library().library("ya29.access")

    assert isinstance(library, Library)
    assert [track.title for track in library.liked_tracks] == ["Get Lucky"]
