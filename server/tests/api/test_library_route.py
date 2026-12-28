import pytest
from fastapi.testclient import TestClient

from tests.fakes import FakeCredits, FakeLibrary, FakePortraits
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import ArtistCredit, Artwork
from ytmusic_server.domain.library import Library, LibraryPlaylist, LikedTrack
from ytmusic_server.domain.track_credits import TrackCredits

_ART = Artwork("https://i.ytimg.com/vi/5NV6Rdv1a3I/maxresdefault.jpg")
_LIBRARY = Library.of(
    [
        LibraryPlaylist(
            playlist_id="PLGfGJFH5ltY8",
            title="Pour courir",
            track_count=42,
            visibility="private",
            artwork=_ART,
        )
    ],
    [
        LikedTrack(
            video_id="5NV6Rdv1a3I",
            title="Get Lucky",
            artist=ArtistCredit(name="Daft Punk"),
            duration_seconds=248,
            artwork=_ART,
        ),
        LikedTrack(video_id="IluRBvnYMoY", title="Give Life Back"),
    ],
)


def _get(library: FakeLibrary, headers: dict[str, str] | None = None) -> tuple[int, object]:
    client = TestClient(
        create_app(
            account_library=library,
            track_credits=FakeCredits(),
            artist_portraits=FakePortraits(),
            env={},
        )
    )
    response = client.get("/v1/library", headers=headers or {"Authorization": "Bearer ya29.a"})
    return response.status_code, response.json()


def test_should_return_the_playlists_and_liked_tracks_of_the_account() -> None:
    library = FakeLibrary(_LIBRARY)

    status, body = _get(library)

    assert status == 200
    assert body == {
        "playlists": [
            {
                "playlistId": "PLGfGJFH5ltY8",
                "title": "Pour courir",
                "trackCount": 42,
                "visibility": "private",
                "artwork": _ART.url,
            }
        ],
        "likedTracks": [
            {
                "videoId": "5NV6Rdv1a3I",
                "title": "Get Lucky",
                "artists": [{"name": "Daft Punk", "artistId": None, "artwork": None}],
                "albumTitle": None,
                "albumId": None,
                "durationSeconds": 248,
                "artwork": _ART.url,
            },
            {
                "videoId": "IluRBvnYMoY",
                "title": "Give Life Back",
                "artists": [],
                "albumTitle": None,
                "albumId": None,
                "durationSeconds": None,
                "artwork": None,
            },
        ],
    }
    assert library.tokens == ["ya29.a"]


def test_should_answer_401_when_google_rejects_the_token() -> None:
    status, body = _get(FakeLibrary(TokenRejected()))

    assert (status, body["code"]) == (401, "token_rejected")  # type: ignore[index]


def test_should_answer_502_when_youtube_is_unavailable() -> None:
    status, body = _get(FakeLibrary(None))

    assert (status, body["code"]) == (502, "oauth_unavailable")  # type: ignore[index]


@pytest.mark.parametrize("headers", [{"X-Other": "1"}, {"Authorization": "Basic abc"}])
def test_should_answer_401_without_calling_google_when_the_token_is_missing(
    headers: dict[str, str],
) -> None:
    library = FakeLibrary(_LIBRARY)

    status, body = _get(library, headers)

    assert (status, body["code"]) == (401, "missing_token")  # type: ignore[index]
    assert library.tokens == []


def test_should_give_the_artists_and_album_known_to_youtube_music() -> None:
    credits_source = FakeCredits(
        {
            "5NV6Rdv1a3I": TrackCredits(
                artists=(ArtistCredit("Daft Punk", "UCRr1xG_2WIDs18a6cIiCxeA"),),
                album_title="Random Access Memories",
                album_id="MPREb_K8qWMWVqXGi",
            )
        }
    )
    portrait = "https://lh3.googleusercontent.com/daft=w1080-h1080"
    app = create_app(
        account_library=FakeLibrary(_LIBRARY),
        track_credits=credits_source,
        artist_portraits=FakePortraits({"UCRr1xG_2WIDs18a6cIiCxeA": Artwork.of(portrait)}),
        env={},
    )

    body = TestClient(app).get("/v1/library", headers={"Authorization": "Bearer ya29.a"}).json()

    lucky, give = body["likedTracks"]
    assert lucky["artists"] == [
        {"name": "Daft Punk", "artistId": "UCRr1xG_2WIDs18a6cIiCxeA", "artwork": portrait}
    ]
    assert (lucky["albumTitle"], lucky["albumId"]) == (
        "Random Access Memories",
        "MPREb_K8qWMWVqXGi",
    )
    assert (give["artists"], give["albumId"]) == ([], None)
