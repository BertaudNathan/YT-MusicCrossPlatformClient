import pytest
from fastapi.testclient import TestClient

from tests.fakes import FakeCredits, FakePlaylists, FakePortraits
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import ArtistCredit, Artwork, CatalogItemNotFound
from ytmusic_server.domain.library import (
    LibraryPlaylist,
    PlaylistOutcome,
    PlaylistPage,
    PlaylistTrack,
)

_ART = Artwork("https://i.ytimg.com/vi/5NV6Rdv1a3I/maxresdefault.jpg")
_PAGE = PlaylistPage.of(
    LibraryPlaylist(
        playlist_id="PLGfGJFH5ltY8",
        title="Pour courir",
        track_count=2,
        visibility="unlisted",
        artwork=_ART,
    ),
    [
        PlaylistTrack(
            video_id="5NV6Rdv1a3I",
            item_id="row-5NV6Rdv1a3I",
            title="Get Lucky",
            artist=ArtistCredit(name="Daft Punk"),
            duration_seconds=248,
            artwork=_ART,
        ),
        PlaylistTrack(video_id="IluRBvnYMoY", item_id="row-IluRBvnYMoY", title="Give Life Back"),
    ],
    "Le dimanche",
)


def _get(
    outcome: PlaylistOutcome | None, playlist_id: str = "PLGfGJFH5ltY8"
) -> tuple[int, dict[str, object], FakePlaylists]:
    playlists = FakePlaylists(outcome)
    client = TestClient(
        create_app(
            account_playlists=playlists,
            track_credits=FakeCredits(),
            artist_portraits=FakePortraits(),
            env={},
        )
    )
    response = client.get(
        f"/v1/playlists/{playlist_id}", headers={"Authorization": "Bearer ya29.a"}
    )
    return response.status_code, response.json(), playlists


def test_should_return_the_playlist_and_its_tracks() -> None:
    status, body, playlists = _get(_PAGE)

    assert status == 200
    assert body == {
        "playlistId": "PLGfGJFH5ltY8",
        "title": "Pour courir",
        "description": "Le dimanche",
        "trackCount": 2,
        "visibility": "unlisted",
        "artwork": _ART.url,
        "tracks": [
            {
                "videoId": "5NV6Rdv1a3I",
                "itemId": "row-5NV6Rdv1a3I",
                "title": "Get Lucky",
                "artists": [{"name": "Daft Punk", "artistId": None, "artwork": None}],
                "albumTitle": None,
                "albumId": None,
                "durationSeconds": 248,
                "artwork": _ART.url,
            },
            {
                "videoId": "IluRBvnYMoY",
                "itemId": "row-IluRBvnYMoY",
                "title": "Give Life Back",
                "artists": [],
                "albumTitle": None,
                "albumId": None,
                "durationSeconds": None,
                "artwork": None,
            },
        ],
    }
    assert playlists.asked == [("ya29.a", "PLGfGJFH5ltY8")]


@pytest.mark.parametrize(
    ("outcome", "status", "code"),
    [
        (CatalogItemNotFound(), 404, "not_found"),
        (TokenRejected(), 401, "token_rejected"),
        (None, 502, "oauth_unavailable"),
    ],
)
def test_should_describe_a_failure_as_a_problem(
    outcome: PlaylistOutcome | None, status: int, code: str
) -> None:
    answered, body, _ = _get(outcome)

    assert (answered, body["code"]) == (status, code)


def test_should_refuse_a_malformed_playlist_id_without_asking_youtube() -> None:
    status, _, playlists = _get(_PAGE, playlist_id="bad%20id")

    assert status == 422
    assert playlists.asked == []
