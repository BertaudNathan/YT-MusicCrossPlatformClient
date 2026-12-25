import json

import httpx2
import pytest

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.library import LibraryPlaylist
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.domain.playlist_edits import (
    ImageRefused,
    ImageSet,
    PlaylistDraft,
    PlaylistEdited,
    PlaylistImage,
    PlaylistRefused,
)
from ytmusic_server.infrastructure.youtube_playlist_writer import YouTubePlaylistWriter

_DRAFT = PlaylistDraft(title="Road trip", description="For the car", visibility="unlisted")
_INSERTED = {
    "id": "PLGfGJFH5ltY8xQ3",
    "snippet": {"title": "Road trip"},
    "status": {"privacyStatus": "unlisted"},
}
_PNG = b"\x89PNG\r\n\x1a\n" + b"\x00" * 24
_IMAGE = PlaylistImage.of(_PNG, "image/png")


def _error(reason: str) -> object:
    return {"error": {"errors": [{"reason": reason}]}}


class _Google:
    """Faux Google : donne chaque réponse de `answers` dans l'ordre, et note les requêtes."""

    def __init__(self, *answers: tuple[int, object]) -> None:
        self._answers = list(answers)
        self.sent: list[httpx2.Request] = []

    def handle(self, request: httpx2.Request) -> httpx2.Response:
        self.sent.append(request)
        status, body = self._answers.pop(0)
        return httpx2.Response(status) if body is None else httpx2.Response(status, json=body)

    def writer(self) -> YouTubePlaylistWriter:
        return YouTubePlaylistWriter(httpx2.Client(transport=httpx2.MockTransport(self.handle)))


def test_should_insert_the_playlist_for_the_token_owner() -> None:
    google = _Google((200, _INSERTED))

    created = google.writer().create("ya29.access", _DRAFT)

    assert created == LibraryPlaylist("PLGfGJFH5ltY8xQ3", "Road trip", 0, "unlisted")
    (request,) = google.sent
    assert (request.method, request.url.path) == ("POST", "/youtube/v3/playlists")
    assert dict(request.url.params) == {"part": "snippet,status"}
    assert request.headers["authorization"] == "Bearer ya29.access"
    assert json.loads(request.content) == {
        "snippet": {"title": "Road trip", "description": "For the car"},
        "status": {"privacyStatus": "unlisted"},
    }


@pytest.mark.parametrize(
    ("status", "body", "outcome"),
    [
        (401, None, TokenRejected()),
        (400, _error("maxPlaylistExceeded"), PlaylistRefused()),
        (400, _error("invalidPlaylistSnippet"), PlaylistRefused()),
    ],
)
def test_should_say_why_a_playlist_is_not_created(
    status: int, body: object, outcome: object
) -> None:
    assert _Google((status, body)).writer().create("ya29.x", _DRAFT) == outcome


@pytest.mark.parametrize(
    ("status", "body"),
    [
        (403, _error("quotaExceeded")),
        (500, None),
        (200, {"id": "not a playlist id!", "snippet": {"title": "x"}}),
    ],
)
def test_should_fail_technically_otherwise(status: int, body: object) -> None:
    with pytest.raises(OAuthUnavailableError) as error:
        _Google((status, body)).writer().create("ya29.secret", _DRAFT)

    assert "ya29.secret" not in str(error.value)


def _parts(request: httpx2.Request) -> tuple[object, bytes, str]:
    """Métadonnées JSON, octets et type de l'image d'un envoi `multipart/related`."""
    boundary = request.headers["content-type"].split("boundary=")[1]
    _, metadata, media, _ = request.content.split(b"--" + boundary.encode())
    meta_head, meta_body = metadata.split(b"\r\n\r\n", 1)
    media_head, media_body = media.split(b"\r\n\r\n", 1)
    assert b"application/json" in meta_head
    return json.loads(meta_body), media_body.removesuffix(b"\r\n"), media_head.decode()


def test_should_upload_the_image_of_the_playlist() -> None:
    google = _Google((200, {"id": "img1"}))
    assert isinstance(_IMAGE, PlaylistImage)

    outcome = google.writer().set_image("ya29.access", "PLGfGJFH5ltY8xQ3", _IMAGE)

    assert outcome == ImageSet()
    (request,) = google.sent
    assert request.method == "POST"
    assert str(request.url).startswith(
        "https://www.googleapis.com/upload/youtube/v3/playlistImages"
    )
    assert dict(request.url.params) == {"part": "snippet", "uploadType": "multipart"}
    assert request.headers["content-type"].startswith("multipart/related; boundary=")
    metadata, image, head = _parts(request)
    assert metadata == {"snippet": {"playlistId": "PLGfGJFH5ltY8xQ3", "type": "hero"}}
    assert image == _PNG
    assert "image/png" in head


def test_should_replace_the_image_the_playlist_already_has() -> None:
    google = _Google(
        (409, _error("imageTypeAlreadyExists")),
        (200, {"items": [{"id": "img1"}]}),
        (200, {"id": "img1"}),
    )
    assert isinstance(_IMAGE, PlaylistImage)

    outcome = google.writer().set_image("ya29.access", "PLGfGJFH5ltY8xQ3", _IMAGE)

    assert outcome == ImageSet()
    _, listing, update = google.sent
    assert (listing.method, listing.url.path) == ("GET", "/youtube/v3/playlistImages")
    assert dict(listing.url.params) == {"part": "id", "playlistId": "PLGfGJFH5ltY8xQ3"}
    assert update.method == "PUT"
    metadata, _, _ = _parts(update)
    assert metadata == {
        "id": "img1",
        "snippet": {"playlistId": "PLGfGJFH5ltY8xQ3", "type": "hero"},
    }


@pytest.mark.parametrize(
    ("status", "body", "outcome"),
    [
        (401, None, TokenRejected()),
        (404, _error("playlistNotFound"), CatalogItemNotFound()),
        (400, _error("invalidImage"), ImageRefused()),
        (403, _error("forbidden"), ImageRefused()),
    ],
)
def test_should_say_why_an_image_is_not_set(status: int, body: object, outcome: object) -> None:
    assert isinstance(_IMAGE, PlaylistImage)

    assert _Google((status, body)).writer().set_image("ya29.x", "PL1x", _IMAGE) == outcome


def test_should_fail_technically_when_youtube_refuses_the_image_for_now() -> None:
    assert isinstance(_IMAGE, PlaylistImage)

    with pytest.raises(OAuthUnavailableError):
        _Google((403, _error("quotaExceeded"))).writer().set_image("ya29.x", "PL1x", _IMAGE)


def test_should_update_the_playlist_whole() -> None:
    google = _Google((200, _INSERTED))

    outcome = google.writer().update("ya29.access", "PL1x", _DRAFT)

    assert outcome == PlaylistEdited()
    (request,) = google.sent
    assert (request.method, request.url.path) == ("PUT", "/youtube/v3/playlists")
    assert dict(request.url.params) == {"part": "snippet,status"}
    assert request.headers["authorization"] == "Bearer ya29.access"
    # YouTube efface un champ absent : la description est toujours envoyée.
    assert json.loads(request.content) == {
        "id": "PL1x",
        "snippet": {"title": "Road trip", "description": "For the car"},
        "status": {"privacyStatus": "unlisted"},
    }


def test_should_delete_the_playlist() -> None:
    google = _Google((204, None))

    outcome = google.writer().delete("ya29.access", "PL1x")

    assert outcome == PlaylistEdited()
    (request,) = google.sent
    assert (request.method, request.url.path) == ("DELETE", "/youtube/v3/playlists")
    assert dict(request.url.params) == {"id": "PL1x"}


_EDIT_FAILURES = [
    (401, None, TokenRejected()),
    (404, _error("playlistNotFound"), CatalogItemNotFound()),
    (403, _error("playlistForbidden"), PlaylistRefused()),
    (400, _error("playlistOperationUnsupported"), PlaylistRefused()),
    (400, _error("invalidPlaylistSnippet"), PlaylistRefused()),
]


@pytest.mark.parametrize(("status", "body", "outcome"), _EDIT_FAILURES)
def test_should_say_why_a_playlist_is_not_edited(
    status: int, body: object, outcome: object
) -> None:
    assert _Google((status, body)).writer().update("ya29.x", "PL1x", _DRAFT) == outcome
    assert _Google((status, body)).writer().delete("ya29.x", "PL1x") == outcome


@pytest.mark.parametrize(("status", "body"), [(403, _error("quotaExceeded")), (500, None)])
def test_should_fail_technically_when_an_edit_is_refused_for_now(status: int, body: object) -> None:
    with pytest.raises(OAuthUnavailableError):
        _Google((status, body)).writer().update("ya29.x", "PL1x", _DRAFT)
    with pytest.raises(OAuthUnavailableError):
        _Google((status, body)).writer().delete("ya29.x", "PL1x")


_ABSENT: tuple[int, object] = (200, {"items": []})


def test_should_add_a_track_at_the_end_of_the_playlist() -> None:
    google = _Google(_ABSENT, (200, {"id": "item1"}))

    outcome = google.writer().add_track("ya29.access", "PL1x", "5NV6Rdv1a3I")

    assert outcome == PlaylistEdited()
    search, insertion = google.sent
    assert (search.method, search.url.path) == ("GET", "/youtube/v3/playlistItems")
    assert dict(search.url.params) == {
        "part": "id",
        "playlistId": "PL1x",
        "videoId": "5NV6Rdv1a3I",
    }
    assert (insertion.method, insertion.url.path) == ("POST", "/youtube/v3/playlistItems")
    assert dict(insertion.url.params) == {"part": "snippet"}
    assert insertion.headers["authorization"] == "Bearer ya29.access"
    assert json.loads(insertion.content) == {
        "snippet": {
            "playlistId": "PL1x",
            "resourceId": {"kind": "youtube#video", "videoId": "5NV6Rdv1a3I"},
        }
    }


def test_should_not_add_twice_a_track_already_there() -> None:
    google = _Google((200, {"items": [{"id": "item1"}]}))

    outcome = google.writer().add_track("ya29.access", "PL1x", "5NV6Rdv1a3I")

    assert outcome == PlaylistEdited()
    assert len(google.sent) == 1


@pytest.mark.parametrize("before", [[], [_ABSENT]])
@pytest.mark.parametrize(
    ("status", "body", "outcome"),
    [
        (401, None, TokenRejected()),
        (404, _error("playlistNotFound"), CatalogItemNotFound()),
        (404, _error("videoNotFound"), CatalogItemNotFound()),
        (403, _error("playlistContainsMaximumNumberOfVideos"), PlaylistRefused()),
        (403, _error("playlistItemsNotAccessible"), PlaylistRefused()),
        (400, _error("playlistOperationUnsupported"), PlaylistRefused()),
    ],
)
def test_should_say_why_a_track_is_not_added(
    *, before: list[tuple[int, object]], status: int, body: object, outcome: object
) -> None:
    google = _Google(*before, (status, body))

    assert google.writer().add_track("ya29.x", "PL1x", "5NV6Rdv1a3I") == outcome


@pytest.mark.parametrize(
    "answers",
    [
        [(200, {"unexpected": True})],
        [(403, _error("quotaExceeded"))],
        # Écritures simultanées dans la même playlist : à réessayer.
        [_ABSENT, (409, _error("SERVICE_UNAVAILABLE"))],
    ],
)
def test_should_fail_technically_when_a_track_is_refused_for_now(
    answers: list[tuple[int, object]],
) -> None:
    with pytest.raises(OAuthUnavailableError):
        _Google(*answers).writer().add_track("ya29.x", "PL1x", "5NV6Rdv1a3I")
