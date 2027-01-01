import pytest
from fastapi.testclient import TestClient

from tests.fakes import FakeRadios, FakeVerifier
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.catalog import ArtistCredit, CatalogItemNotFound, TrackResult
from ytmusic_server.domain.radio import Radio

_BEARER = {"Authorization": "Bearer ya29.access"}
_DAFT = "UCRr1xG_2WIDs18a6cIiCxeA"
_TRACK_RADIO = "/v1/tracks/4D7u5KF7SP8/radio"
_ARTIST_RADIO = f"/v1/artists/{_DAFT}/radio"
_PATHS = [_TRACK_RADIO, _ARTIST_RADIO]
_RADIO = Radio(
    (
        TrackResult(
            video_id="4D7u5KF7SP8",
            title="Get Lucky",
            type="song",
            artists=(ArtistCredit("Daft Punk", _DAFT),),
            duration_seconds=370,
        ),
    )
)


def _client(radios: FakeRadios, verifier: FakeVerifier | None = None) -> TestClient:
    app = create_app(radios=radios, token_verifier=verifier or FakeVerifier(), env={})
    return TestClient(app, raise_server_exceptions=False)


@pytest.mark.parametrize(
    ("path", "started"),
    [(_TRACK_RADIO, ("track", "4D7u5KF7SP8", "fr")), (_ARTIST_RADIO, ("artist", _DAFT, "fr"))],
)
def test_should_return_the_tracks_of_a_radio(path: str, started: tuple[str, str, str]) -> None:
    radios = FakeRadios(_RADIO)

    response = _client(radios).get(path, headers={**_BEARER, "Accept-Language": "fr"})

    assert response.status_code == 200
    assert response.json() == {
        "tracks": [
            {
                "kind": "track",
                "type": "song",
                "videoId": "4D7u5KF7SP8",
                "title": "Get Lucky",
                "artists": [{"name": "Daft Punk", "artistId": _DAFT}],
                "albumTitle": None,
                "albumId": None,
                "durationSeconds": 370,
                "explicit": False,
                "artwork": None,
            }
        ]
    }
    assert radios.started == [started]


@pytest.mark.parametrize("path", _PATHS)
def test_should_answer_404_without_a_radio(path: str) -> None:
    response = _client(FakeRadios(CatalogItemNotFound())).get(path, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (404, "not_found")


@pytest.mark.parametrize("path", _PATHS)
def test_should_start_nothing_for_a_rejected_token(path: str) -> None:
    radios = FakeRadios(_RADIO)

    response = _client(radios, FakeVerifier(accepted=False)).get(path, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (401, "token_rejected")
    assert radios.started == []


@pytest.mark.parametrize(
    ("path", "parameter"),
    [("/v1/tracks/short/radio", "videoId"), ("/v1/artists/UCshort/radio", "artistId")],
)
def test_should_refuse_a_malformed_id_by_naming_it(path: str, parameter: str) -> None:
    radios = FakeRadios(_RADIO)

    response = _client(radios).get(path, headers=_BEARER)

    assert response.status_code == 422
    assert {error["parameter"] for error in response.json()["errors"]} == {parameter}
    assert radios.started == []


@pytest.mark.parametrize("path", _PATHS)
def test_should_answer_502_when_youtube_music_is_unavailable(path: str) -> None:
    response = _client(FakeRadios(None)).get(path, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (502, "oauth_unavailable")


@pytest.mark.parametrize("path", _PATHS)
def test_should_answer_503_when_sign_in_is_not_configured(path: str) -> None:
    response = TestClient(create_app(radios=FakeRadios(_RADIO), env={})).get(path, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (503, "oauth_not_configured")
