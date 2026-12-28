import pytest
from fastapi.testclient import TestClient

from tests.fakes import FakeCatalog, FakeVerifier
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.catalog import (
    AlbumPage,
    AlbumResult,
    AlbumTrack,
    ArtistCredit,
    ArtistPage,
    Artwork,
    CatalogItemNotFound,
    TrackResult,
)

_BEARER = {"Authorization": "Bearer ya29.access"}
_RAM = "MPREb_K8qWMWVqXGi"
_DAFT = "UCRr1xG_2WIDs18a6cIiCxeA"
_ART = Artwork("https://yt3.googleusercontent.com/a=w1080-h1080")
_CREDIT = ArtistCredit(name="Daft Punk", artist_id=_DAFT)
_ALBUM = AlbumPage(
    album_id=_RAM,
    title="Random Access Memories",
    artists=(_CREDIT,),
    year=2013,
    artwork=_ART,
    tracks=(
        AlbumTrack(
            video_id="IluRBvnYMoY",
            title="Give Life Back to Music",
            artists=(_CREDIT,),
            track_number=1,
            duration_seconds=276,
        ),
    ),
)
_ARTIST = ArtistPage(
    artist_id=_DAFT,
    name="Daft Punk",
    description="Duo.",
    artwork=_ART,
    top_tracks=(TrackResult(video_id="khnokW3Mw24", title="Instant Crush", type="song"),),
    albums=(AlbumResult(album_id=_RAM, title="Random Access Memories", year=2013),),
)


def _client(catalog: FakeCatalog, verifier: FakeVerifier | None = None) -> TestClient:
    app = create_app(catalog=catalog, token_verifier=verifier or FakeVerifier(), env={})
    return TestClient(app, raise_server_exceptions=False)


def test_should_return_an_album_and_its_tracks() -> None:
    catalog = FakeCatalog(album=_ALBUM)

    response = _client(catalog).get(
        f"/v1/albums/{_RAM}", headers={**_BEARER, "Accept-Language": "fr"}
    )

    assert response.status_code == 200
    assert response.json() == {
        "albumId": _RAM,
        "title": "Random Access Memories",
        "artists": [{"name": "Daft Punk", "artistId": _DAFT}],
        "year": 2013,
        "explicit": False,
        "artwork": _ART.url,
        "tracks": [
            {
                "videoId": "IluRBvnYMoY",
                "title": "Give Life Back to Music",
                "artists": [{"name": "Daft Punk", "artistId": _DAFT}],
                "trackNumber": 1,
                "durationSeconds": 276,
                "explicit": False,
            }
        ],
    }
    assert catalog.opened == [("album", _RAM, "fr")]


def test_should_return_an_artist_and_its_music() -> None:
    response = _client(FakeCatalog(artist=_ARTIST)).get(f"/v1/artists/{_DAFT}", headers=_BEARER)

    assert response.status_code == 200
    body = response.json()
    assert (body["artistId"], body["name"], body["description"]) == (_DAFT, "Daft Punk", "Duo.")
    assert [track["kind"] for track in body["topTracks"]] == ["track"]
    assert body["albums"][0]["kind"] == "album"
    assert body["singles"] == []


@pytest.mark.parametrize("path", [f"/v1/albums/{_RAM}", f"/v1/artists/{_DAFT}"])
def test_should_answer_404_for_an_unknown_page(path: str) -> None:
    catalog = FakeCatalog(album=CatalogItemNotFound(), artist=CatalogItemNotFound())

    response = _client(catalog).get(path, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (404, "not_found")


@pytest.mark.parametrize("path", [f"/v1/albums/{_RAM}", f"/v1/artists/{_DAFT}"])
def test_should_answer_401_without_opening_for_a_rejected_token(path: str) -> None:
    catalog = FakeCatalog(album=_ALBUM, artist=_ARTIST)

    response = _client(catalog, FakeVerifier(accepted=False)).get(path, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (401, "token_rejected")
    assert catalog.opened == []


@pytest.mark.parametrize(
    ("path", "parameter"),
    [("/v1/albums/not-an-album", "albumId"), ("/v1/artists/UCshort", "artistId")],
)
def test_should_refuse_a_malformed_id_by_naming_it(path: str, parameter: str) -> None:
    catalog = FakeCatalog(album=_ALBUM, artist=_ARTIST)

    response = _client(catalog).get(path, headers=_BEARER)

    assert response.status_code == 422
    assert {error["parameter"] for error in response.json()["errors"]} == {parameter}
    assert catalog.opened == []


@pytest.mark.parametrize("path", [f"/v1/albums/{_RAM}", f"/v1/artists/{_DAFT}"])
def test_should_answer_502_when_youtube_music_is_unavailable(path: str) -> None:
    response = _client(FakeCatalog()).get(path, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (502, "oauth_unavailable")


@pytest.mark.parametrize("path", [f"/v1/albums/{_RAM}", f"/v1/artists/{_DAFT}"])
def test_should_answer_503_when_sign_in_is_not_configured(path: str) -> None:
    app = create_app(catalog=FakeCatalog(album=_ALBUM, artist=_ARTIST), env={})

    response = TestClient(app).get(path, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (503, "oauth_not_configured")
