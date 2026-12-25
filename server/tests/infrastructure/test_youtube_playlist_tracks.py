import json

import httpx2
import pytest

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.domain.playlist_edits import PlaylistEdited, PlaylistRefused
from ytmusic_server.infrastructure.youtube_playlist_tracks import YouTubePlaylistTracks

_A, _B, _C = "aaaaaaaaaaa", "bbbbbbbbbbb", "ccccccccccc"


def _error(reason: str) -> object:
    return {"error": {"errors": [{"reason": reason}]}}


def _page(*videos: str, first: int = 0, following: str | None = None) -> tuple[int, object]:
    """Titres d'une playlist à partir de la place `first`, chacun nommé `item<place>`."""
    items = [
        {"id": f"item{at}", "snippet": {"position": at, "resourceId": {"videoId": video}}}
        for at, video in enumerate(videos, first)
    ]
    return 200, {"items": items} | ({"nextPageToken": following} if following else {})


class _Google:
    """Faux Google : donne chaque réponse de `answers` dans l'ordre, et note les requêtes."""

    def __init__(self, *answers: tuple[int, object]) -> None:
        self._answers = list(answers)
        self.sent: list[httpx2.Request] = []

    def handle(self, request: httpx2.Request) -> httpx2.Response:
        self.sent.append(request)
        status, body = self._answers.pop(0)
        return httpx2.Response(status) if body is None else httpx2.Response(status, json=body)

    def tracks(self) -> YouTubePlaylistTracks:
        return YouTubePlaylistTracks(httpx2.Client(transport=httpx2.MockTransport(self.handle)))


_ABSENT: tuple[int, object] = (200, {"items": []})


def test_should_add_a_track_at_the_end_of_the_playlist() -> None:
    google = _Google(_ABSENT, (200, {"id": "item1"}))

    outcome = google.tracks().add("ya29.access", "PL1x", "5NV6Rdv1a3I")

    assert outcome == PlaylistEdited()
    search, insertion = google.sent
    assert (search.method, search.url.path) == ("GET", "/youtube/v3/playlistItems")
    assert dict(search.url.params) == {
        "part": "snippet",
        "playlistId": "PL1x",
        "maxResults": "50",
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
    google = _Google(_page("5NV6Rdv1a3I"))

    outcome = google.tracks().add("ya29.access", "PL1x", "5NV6Rdv1a3I")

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

    assert google.tracks().add("ya29.x", "PL1x", "5NV6Rdv1a3I") == outcome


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
        _Google(*answers).tracks().add("ya29.x", "PL1x", "5NV6Rdv1a3I")


def test_should_remove_every_copy_of_the_track() -> None:
    google = _Google(_page(_A, _A), (204, None), (204, None))

    outcome = google.tracks().remove("ya29.access", "PL1x", _A, keep=0)

    assert outcome == PlaylistEdited()
    search, *deletions = google.sent
    assert dict(search.url.params)["videoId"] == _A
    assert [(r.method, r.url.path, dict(r.url.params)) for r in deletions] == [
        ("DELETE", "/youtube/v3/playlistItems", {"id": "item0"}),
        ("DELETE", "/youtube/v3/playlistItems", {"id": "item1"}),
    ]


def test_should_keep_the_first_copies_asked_for() -> None:
    _, body = _page(_A, _A)
    assert isinstance(body, dict)
    # Google ne promet pas l'ordre des titres : leur place fait foi.
    google = _Google((200, {"items": body["items"][::-1]}), (204, None))

    assert google.tracks().remove("ya29.x", "PL1x", _A, keep=1) == PlaylistEdited()

    assert [dict(r.url.params) for r in google.sent[1:]] == [{"id": "item1"}]


@pytest.mark.parametrize("answers", [[_page()], [_page(_A), (404, _error("playlistItemNotFound"))]])
def test_should_have_nothing_to_remove_when_the_track_is_gone(
    answers: list[tuple[int, object]],
) -> None:
    assert _Google(*answers).tracks().remove("ya29.x", "PL1x", _A, keep=0) == PlaylistEdited()


@pytest.mark.parametrize(
    ("after", "moved", "position"),
    [(None, _C, 0), (_A, _C, 1), (_C, _A, 2), (_B, _A, 1)],
)
def test_should_move_the_track_right_after_another(
    after: str | None, moved: str, position: int
) -> None:
    google = _Google(_page(_A, _B, _C), (200, {"id": "item"}))

    outcome = google.tracks().move("ya29.access", "PL1x", moved, after=after)

    assert outcome == PlaylistEdited()
    listing, update = google.sent
    assert "videoId" not in listing.url.params
    assert (update.method, update.url.path) == ("PUT", "/youtube/v3/playlistItems")
    assert dict(update.url.params) == {"part": "snippet"}
    assert json.loads(update.content) == {
        "id": f"item{[_A, _B, _C].index(moved)}",
        "snippet": {
            "playlistId": "PL1x",
            "resourceId": {"kind": "youtube#video", "videoId": moved},
            "position": position,
        },
    }


@pytest.mark.parametrize(("after", "moved"), [(None, _A), (_A, _B)])
def test_should_write_nothing_when_the_track_is_in_its_place(after: str | None, moved: str) -> None:
    google = _Google(_page(_A, _B, _C))

    assert google.tracks().move("ya29.x", "PL1x", moved, after=after) == PlaylistEdited()
    assert len(google.sent) == 1


def test_should_look_for_the_tracks_on_every_page() -> None:
    google = _Google(_page(_A, _B, following="next"), _page(_C, first=2), (200, {"id": "item2"}))

    assert google.tracks().move("ya29.x", "PL1x", _C, after=_A) == PlaylistEdited()

    assert google.sent[1].url.params["pageToken"] == "next"
    assert json.loads(google.sent[2].content)["snippet"]["position"] == 1


@pytest.mark.parametrize(("after", "moved"), [(_C, _A), (None, _C), (_A, _A)])
def test_should_not_find_the_place_of_a_missing_track(after: str | None, moved: str) -> None:
    google = _Google(_page(_A, _B))

    assert google.tracks().move("ya29.x", "PL1x", moved, after=after) == CatalogItemNotFound()


@pytest.mark.parametrize(
    ("status", "reason", "outcome"),
    [
        (401, "authError", TokenRejected()),
        (400, "manualSortRequired", PlaylistRefused()),
        (400, "invalidPlaylistItemPosition", PlaylistRefused()),
        (403, "playlistItemsNotAccessible", PlaylistRefused()),
        (404, "playlistItemNotFound", CatalogItemNotFound()),
    ],
)
def test_should_say_why_a_track_is_not_moved(status: int, reason: str, outcome: object) -> None:
    google = _Google(_page(_A, _B), (status, _error(reason)))

    assert google.tracks().move("ya29.x", "PL1x", _B, after=None) == outcome


def test_should_say_why_a_track_is_not_removed() -> None:
    google = _Google(_page(_A), (403, _error("playlistItemsNotAccessible")))

    assert google.tracks().remove("ya29.x", "PL1x", _A, keep=0) == PlaylistRefused()


def test_should_say_why_the_tracks_are_not_read() -> None:
    refused = 404, _error("playlistNotFound")

    assert _Google(refused).tracks().move("a", "PL1x", _A, after=None) == CatalogItemNotFound()
    assert _Google(refused).tracks().remove("a", "PL1x", _A, keep=0) == CatalogItemNotFound()
