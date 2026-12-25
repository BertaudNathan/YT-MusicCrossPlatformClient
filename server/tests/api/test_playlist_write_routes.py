import pytest
from fastapi.testclient import TestClient

from tests.fakes import FakePlaylistWriter
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import LibraryPlaylist
from ytmusic_server.domain.playlist_edits import (
    ImageRefused,
    ImageSet,
    PlaylistDraft,
    PlaylistEdited,
    PlaylistRefused,
)

_BEARER = {"Authorization": "Bearer ya29.a"}
_KEY = {"Idempotency-Key": "3f6c2b9e-8a1d-4c5e-9b7a-2d4e6f8a0b1c"}
_BODY = {"title": "Road trip", "description": "For the car", "visibility": "private"}
_CREATED = LibraryPlaylist("PLGfGJFH5ltY8xQ3", "Road trip", 0, "private")
_PNG = b"\x89PNG\r\n\x1a\n" + b"\x00" * 24
_PATH = "/v1/playlists/PLGfGJFH5ltY8xQ3"
_TRACK_PATH = f"{_PATH}/tracks/5NV6Rdv1a3I"
_IMAGE_PATH = "/v1/playlists/PLGfGJFH5ltY8xQ3/image"


def _client(writer: FakePlaylistWriter) -> TestClient:
    return TestClient(create_app(playlist_writer=writer, env={}))


def test_should_create_the_playlist() -> None:
    writer = FakePlaylistWriter(created=_CREATED)

    response = _client(writer).post("/v1/library/playlists", json=_BODY, headers=_BEARER | _KEY)

    assert response.status_code == 201
    assert response.json() == {
        "playlistId": "PLGfGJFH5ltY8xQ3",
        "title": "Road trip",
        "trackCount": 0,
        "visibility": "private",
        "artwork": None,
    }
    assert writer.created_for == [
        (
            "ya29.a",
            PlaylistDraft(title="Road trip", description="For the car", visibility="private"),
        )
    ]


@pytest.mark.parametrize(
    ("body", "headers"),
    [
        (_BODY, _BEARER),
        (_BODY, _BEARER | {"Idempotency-Key": "not-a-uuid"}),
        (_BODY | {"title": ""}, _BEARER | _KEY),
        (_BODY | {"title": "x" * 151}, _BEARER | _KEY),
        (_BODY | {"title": "<b>Rock</b>"}, _BEARER | _KEY),
        (_BODY | {"description": "<a href='x'>here</a>"}, _BEARER | _KEY),
        (_BODY | {"description": "x" * 5001}, _BEARER | _KEY),
        (_BODY | {"visibility": "secret"}, _BEARER | _KEY),
        (_BODY | {"owner": "someone"}, _BEARER | _KEY),
    ],
)
def test_should_refuse_an_invalid_creation_without_asking_youtube(
    body: object, headers: dict[str, str]
) -> None:
    writer = FakePlaylistWriter(created=_CREATED)

    response = _client(writer).post("/v1/library/playlists", json=body, headers=headers)

    assert response.status_code == 422
    assert writer.created_for == []


def test_should_accept_a_heart_or_a_comparison() -> None:
    writer = FakePlaylistWriter(created=_CREATED)
    body = _BODY | {"title": "Rock <3", "description": "1 < 2 > 0"}

    response = _client(writer).post("/v1/library/playlists", json=body, headers=_BEARER | _KEY)

    assert response.status_code == 201


@pytest.mark.parametrize(
    ("outcome", "status", "code"),
    [
        (TokenRejected(), 401, "token_rejected"),
        (PlaylistRefused(), 409, "playlist_refused"),
        (None, 502, "oauth_unavailable"),
    ],
)
def test_should_describe_a_failed_creation(outcome: object, status: int, code: str) -> None:
    response = _client(FakePlaylistWriter(created=outcome)).post(  # type: ignore[arg-type]
        "/v1/library/playlists", json=_BODY, headers=_BEARER | _KEY
    )

    assert response.status_code == status
    assert response.json()["code"] == code


def test_should_set_the_image_of_the_playlist() -> None:
    writer = FakePlaylistWriter(image=ImageSet())

    response = _client(writer).put(
        _IMAGE_PATH, content=_PNG, headers=_BEARER | {"Content-Type": "image/png"}
    )

    assert (response.status_code, response.content) == (204, b"")
    ((token, playlist_id, image),) = writer.images_for
    assert (token, playlist_id, image.content, image.media_type) == (
        "ya29.a",
        "PLGfGJFH5ltY8xQ3",
        _PNG,
        "image/png",
    )


@pytest.mark.parametrize(
    ("content", "media_type"),
    [
        (_PNG, "image/jpeg"),
        (_PNG, "image/gif"),
        (_PNG + b"\x00" * (2 * 1024 * 1024), "image/png"),
    ],
)
def test_should_refuse_an_image_that_is_not_a_small_png_or_jpeg(
    content: bytes, media_type: str
) -> None:
    writer = FakePlaylistWriter(image=ImageSet())

    response = _client(writer).put(
        _IMAGE_PATH, content=content, headers=_BEARER | {"Content-Type": media_type}
    )

    assert (response.status_code, response.json()["code"]) == (409, "image_refused")
    assert writer.images_for == []


@pytest.mark.parametrize(
    ("outcome", "status", "code"),
    [
        (TokenRejected(), 401, "token_rejected"),
        (CatalogItemNotFound(), 404, "not_found"),
        (ImageRefused(), 409, "image_refused"),
        (None, 502, "oauth_unavailable"),
    ],
)
def test_should_describe_a_failed_image(outcome: object, status: int, code: str) -> None:
    response = _client(FakePlaylistWriter(image=outcome)).put(  # type: ignore[arg-type]
        _IMAGE_PATH, content=_PNG, headers=_BEARER | {"Content-Type": "image/png"}
    )

    assert response.status_code == status
    assert response.json()["code"] == code


def test_should_refuse_a_malformed_playlist_id() -> None:
    response = _client(FakePlaylistWriter(image=ImageSet())).put(
        "/v1/playlists/x/image", content=_PNG, headers=_BEARER | {"Content-Type": "image/png"}
    )

    assert response.status_code == 422


def test_should_update_the_playlist() -> None:
    writer = FakePlaylistWriter(edited=PlaylistEdited())

    response = _client(writer).put(_PATH, json=_BODY, headers=_BEARER)

    assert (response.status_code, response.content) == (204, b"")
    assert writer.updated_for == [
        (
            "ya29.a",
            "PLGfGJFH5ltY8xQ3",
            PlaylistDraft(title="Road trip", description="For the car", visibility="private"),
        )
    ]


@pytest.mark.parametrize(
    ("path", "body"),
    [
        (_PATH, _BODY | {"title": ""}),
        (_PATH, _BODY | {"title": "<b>Rock</b>"}),
        (_PATH, {"title": "Road trip", "visibility": "private"}),
        ("/v1/playlists/x", _BODY),
    ],
)
def test_should_refuse_an_invalid_update_without_asking_youtube(path: str, body: object) -> None:
    writer = FakePlaylistWriter(edited=PlaylistEdited())

    response = _client(writer).put(path, json=body, headers=_BEARER)

    assert response.status_code == 422
    assert writer.updated_for == []


def test_should_delete_the_playlist() -> None:
    writer = FakePlaylistWriter(edited=PlaylistEdited())

    response = _client(writer).delete(_PATH, headers=_BEARER)

    assert (response.status_code, response.content) == (204, b"")
    assert writer.deleted_for == [("ya29.a", "PLGfGJFH5ltY8xQ3")]


def test_should_add_the_track_to_the_playlist() -> None:
    writer = FakePlaylistWriter(edited=PlaylistEdited())

    response = _client(writer).put(_TRACK_PATH, headers=_BEARER)

    assert (response.status_code, response.content) == (204, b"")
    assert writer.added_for == [("ya29.a", "PLGfGJFH5ltY8xQ3", "5NV6Rdv1a3I")]


@pytest.mark.parametrize("path", [f"{_PATH}/tracks/short", "/v1/playlists/x/tracks/5NV6Rdv1a3I"])
def test_should_refuse_a_malformed_track_without_asking_youtube(path: str) -> None:
    writer = FakePlaylistWriter(edited=PlaylistEdited())

    response = _client(writer).put(path, headers=_BEARER)

    assert response.status_code == 422
    assert writer.added_for == []


@pytest.mark.parametrize(
    ("method", "path", "body"),
    [("PUT", _PATH, _BODY), ("DELETE", _PATH, None), ("PUT", _TRACK_PATH, None)],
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
    response = _client(FakePlaylistWriter(edited=outcome)).request(  # type: ignore[arg-type]
        method, path, json=body, headers=_BEARER
    )

    assert response.status_code == status
    assert response.json()["code"] == code
