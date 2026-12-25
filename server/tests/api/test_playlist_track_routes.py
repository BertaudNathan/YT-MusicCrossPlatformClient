import pytest
from fastapi.testclient import TestClient

from tests.playlist_fakes import FakePlaylistTracks
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.playlist_edits import PlaylistRefused

_BEARER = {"Authorization": "Bearer ya29.a"}
_PLAYLIST = "PLGfGJFH5ltY8xQ3"
_VIDEO = "5NV6Rdv1a3I"
_OTHER = "IluRBvnYMoY"
_PATH = f"/v1/playlists/{_PLAYLIST}/tracks/{_VIDEO}"
_POSITION = f"{_PATH}/position"


def _client(tracks: FakePlaylistTracks) -> TestClient:
    return TestClient(create_app(playlist_tracks=tracks, env={}))


def test_should_add_the_track_to_the_playlist() -> None:
    tracks = FakePlaylistTracks()

    response = _client(tracks).put(_PATH, headers=_BEARER)

    assert (response.status_code, response.content) == (204, b"")
    assert tracks.asked == [("add", "ya29.a", _PLAYLIST, _VIDEO)]


@pytest.mark.parametrize(("query", "keep"), [("", 0), ("?keep=2", 2)])
def test_should_remove_the_track_from_the_playlist(query: str, keep: int) -> None:
    tracks = FakePlaylistTracks()

    response = _client(tracks).delete(_PATH + query, headers=_BEARER)

    assert (response.status_code, response.content) == (204, b"")
    assert tracks.asked == [("remove", "ya29.a", _PLAYLIST, _VIDEO, keep)]


@pytest.mark.parametrize("after", [_OTHER, None])
def test_should_move_the_track_in_the_playlist(after: str | None) -> None:
    tracks = FakePlaylistTracks()

    response = _client(tracks).put(_POSITION, json={"after": after}, headers=_BEARER)

    assert (response.status_code, response.content) == (204, b"")
    assert tracks.asked == [("move", "ya29.a", _PLAYLIST, _VIDEO, after)]


@pytest.mark.parametrize(
    ("method", "path", "body"),
    [
        ("PUT", f"/v1/playlists/{_PLAYLIST}/tracks/short", None),
        ("PUT", f"/v1/playlists/x/tracks/{_VIDEO}", None),
        ("DELETE", f"{_PATH}?keep=-1", None),
        ("DELETE", f"{_PATH}?keep=1000", None),
        ("PUT", _POSITION, {}),
        ("PUT", _POSITION, {"after": "short"}),
        ("PUT", _POSITION, {"after": None, "position": 2}),
    ],
)
def test_should_refuse_a_malformed_request_without_asking_youtube(
    method: str, path: str, body: object
) -> None:
    tracks = FakePlaylistTracks()

    response = _client(tracks).request(method, path, json=body, headers=_BEARER)

    assert response.status_code == 422
    assert tracks.asked == []


@pytest.mark.parametrize(
    ("method", "path", "body"),
    [("PUT", _PATH, None), ("DELETE", _PATH, None), ("PUT", _POSITION, {"after": None})],
)
@pytest.mark.parametrize(
    ("outcome", "status", "code"),
    [
        (TokenRejected(), 401, "token_rejected"),
        (CatalogItemNotFound(), 404, "not_found"),
        (PlaylistRefused(), 409, "playlist_refused"),
        (None, 502, "oauth_unavailable"),
    ],
)
def test_should_describe_a_failed_edit(  # noqa: PLR0913 — un paramètre par cause et par effet
    *, method: str, path: str, body: object, outcome: object, status: int, code: str
) -> None:
    response = _client(FakePlaylistTracks(outcome)).request(  # type: ignore[arg-type]
        method, path, json=body, headers=_BEARER
    )

    assert response.status_code == status
    assert response.json()["code"] == code


@pytest.mark.parametrize("path", [_PATH, _POSITION])
def test_should_require_a_token(path: str) -> None:
    tracks = FakePlaylistTracks()

    assert _client(tracks).put(path, json={"after": None}).status_code == 401
    assert tracks.asked == []
