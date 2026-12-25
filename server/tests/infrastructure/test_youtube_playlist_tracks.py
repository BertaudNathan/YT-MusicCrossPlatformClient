import json

import httpx2
import pytest

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.domain.playlist_edits import PlaylistEdited, PlaylistRefused, PlaylistRow
from ytmusic_server.infrastructure.youtube_playlist_tracks import YouTubePlaylistTracks

_A, _B = "aaaaaaaaaaa", "bbbbbbbbbbb"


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

    outcome = google.tracks().remove("ya29.access", "PL1x", PlaylistRow(_A), keep=0)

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

    assert google.tracks().remove("ya29.x", "PL1x", PlaylistRow(_A), keep=1) == PlaylistEdited()

    assert [dict(r.url.params) for r in google.sent[1:]] == [{"id": "item1"}]


@pytest.mark.parametrize("answers", [[_page()], [_page(_A), (404, _error("playlistItemNotFound"))]])
def test_should_have_nothing_to_remove_when_the_track_is_gone(
    answers: list[tuple[int, object]],
) -> None:
    assert (
        _Google(*answers).tracks().remove("ya29.x", "PL1x", PlaylistRow(_A), keep=0)
        == PlaylistEdited()
    )


def test_should_only_remove_the_row_asked_for() -> None:
    google = _Google(_page(_A, _A), (204, None))

    outcome = google.tracks().remove("ya29.x", "PL1x", PlaylistRow(_A, "item0"), keep=0)

    assert outcome == PlaylistEdited()
    assert [dict(r.url.params) for r in google.sent[1:]] == [{"id": "item0"}]


def test_should_leave_the_other_copies_when_the_row_is_gone() -> None:
    google = _Google(_page(_A, _A))

    outcome = google.tracks().remove("ya29.x", "PL1x", PlaylistRow(_A, "gone"), keep=0)

    assert outcome == PlaylistEdited()
    assert len(google.sent) == 1


@pytest.mark.parametrize(
    ("source", "anchor", "position"),
    # Au-delà de la première page aussi : seuls les deux titres sont lus.
    [(2, None, 0), (2, 0, 1), (0, 2, 2), (4000, 1200, 1201), (1200, 4000, 4000)],
)
def test_should_move_the_track_right_after_another(
    source: int, anchor: int | None, position: int
) -> None:
    lists = [_page(_A, first=source)] + ([] if anchor is None else [_page(_B, first=anchor)])
    google = _Google(*lists, (200, {"id": "item"}))

    after = None if anchor is None else PlaylistRow(_B)
    outcome = google.tracks().move("ya29.access", "PL1x", PlaylistRow(_A), after=after)

    assert outcome == PlaylistEdited()
    *reads, update = google.sent
    assert [r.url.params["videoId"] for r in reads] == [_A, _B][: len(lists)]
    assert (update.method, update.url.path) == ("PUT", "/youtube/v3/playlistItems")
    assert dict(update.url.params) == {"part": "snippet"}
    assert json.loads(update.content) == {
        "id": f"item{source}",
        "snippet": {
            "playlistId": "PL1x",
            "resourceId": {"kind": "youtube#video", "videoId": _A},
            "position": position,
        },
    }


def test_should_move_one_copy_after_another() -> None:
    google = _Google(_page(_A, _A, _A), _page(_A, _A, _A), (200, {"id": "item2"}))

    moved, after = PlaylistRow(_A, "item2"), PlaylistRow(_A, "item0")
    assert google.tracks().move("a", "PL1x", moved, after=after) == PlaylistEdited()

    update = json.loads(google.sent[-1].content)
    assert (update["id"], update["snippet"]["position"]) == ("item2", 1)


@pytest.mark.parametrize(("source", "anchor"), [(0, None), (4, 3)])
def test_should_write_nothing_when_the_track_is_in_its_place(
    source: int, anchor: int | None
) -> None:
    lists = [_page(_A, first=source)] + ([] if anchor is None else [_page(_B, first=anchor)])
    google = _Google(*lists)

    after = None if anchor is None else PlaylistRow(_B)
    assert google.tracks().move("a", "PL1x", PlaylistRow(_A), after=after) == PlaylistEdited()
    assert len(google.sent) == len(lists)


@pytest.mark.parametrize(
    ("moved", "after", "answers"),
    [
        (PlaylistRow(_A), None, [_page()]),
        (PlaylistRow(_A, "gone"), None, [_page(_A)]),
        (PlaylistRow(_A), PlaylistRow(_B), [_page(_A), _page()]),
        (PlaylistRow(_A), PlaylistRow(_B, "gone"), [_page(_A), _page(_B, first=1)]),
        (PlaylistRow(_A), PlaylistRow(_A), [_page(_A), _page(_A)]),
    ],
)
def test_should_not_find_the_place_of_a_missing_track(
    moved: PlaylistRow, after: PlaylistRow | None, answers: list[tuple[int, object]]
) -> None:
    google = _Google(*answers)

    assert google.tracks().move("a", "PL1x", moved, after=after) == CatalogItemNotFound()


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
    google = _Google(_page(_A, first=1), (status, _error(reason)))

    assert google.tracks().move("ya29.x", "PL1x", PlaylistRow(_A), after=None) == outcome


def test_should_say_why_a_track_is_not_removed() -> None:
    google = _Google(_page(_A), (403, _error("playlistItemsNotAccessible")))

    assert google.tracks().remove("ya29.x", "PL1x", PlaylistRow(_A), keep=0) == PlaylistRefused()


def test_should_say_why_the_tracks_are_not_read() -> None:
    refused, row = (404, _error("playlistNotFound")), PlaylistRow(_A)

    assert _Google(refused).tracks().move("a", "PL1x", row, after=None) == CatalogItemNotFound()
    assert _Google(refused).tracks().remove("a", "PL1x", row, keep=0) == CatalogItemNotFound()
