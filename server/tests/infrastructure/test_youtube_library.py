from typing import Any

import httpx2
import pytest

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import ArtistCredit, Artwork
from ytmusic_server.domain.library import Library, LibraryPlaylist, LikedTrack
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.youtube_library import YouTubeLibrary

_ART = "https://i.ytimg.com/vi/5NV6Rdv1a3I/maxresdefault.jpg"
_PLAYLIST: dict[str, Any] = {
    "id": "PLGfGJFH5ltY8",
    "snippet": {
        "title": "Pour courir",
        "thumbnails": {
            "default": {"url": "https://i.ytimg.com/vi/5NV6Rdv1a3I/default.jpg"},
            "maxres": {"url": _ART},
        },
    },
    "contentDetails": {"itemCount": 42},
    "status": {"privacyStatus": "private"},
}
_SONG: dict[str, Any] = {
    "id": "5NV6Rdv1a3I",
    "snippet": {
        "title": "Get Lucky",
        "channelTitle": "Daft Punk - Topic",
        "categoryId": "10",
        "thumbnails": {"high": {"url": _ART}},
    },
    "contentDetails": {"duration": "PT4M8S"},
}
_VLOG: dict[str, Any] = {
    "id": "aaaaaaaaaaa",
    "snippet": {"title": "Vlog", "channelTitle": "Léa", "categoryId": "22"},
    "contentDetails": {"duration": "PT10M"},
}

type Pages = dict[str, list[dict[str, Any]]]


class _Google:
    """Faux Google : sert les pages de chaque ressource, dans l'ordre, et note les requêtes."""

    def __init__(self, pages: Pages, status: int = 200) -> None:
        self._pages = pages
        self._status = status
        self.sent: list[httpx2.Request] = []

    def handle(self, request: httpx2.Request) -> httpx2.Response:
        self.sent.append(request)
        resource = request.url.path.rsplit("/", 1)[-1]
        token = request.url.params.get("pageToken")
        index = int(token) if token else 0
        page = self._pages.get(resource, [{}])[index]
        return httpx2.Response(self._status, json=page)

    def library(self) -> YouTubeLibrary:
        return YouTubeLibrary(httpx2.Client(transport=httpx2.MockTransport(self.handle)))


def _one_page(playlists: list[Any], videos: list[Any]) -> Pages:
    return {"playlists": [{"items": playlists}], "videos": [{"items": videos}]}


def test_should_read_the_playlists_and_liked_songs_of_the_token_owner() -> None:
    google = _Google(_one_page([_PLAYLIST], [_SONG]))

    library = google.library().library("ya29.access")

    assert library == Library.of(
        [
            LibraryPlaylist(
                playlist_id="PLGfGJFH5ltY8",
                title="Pour courir",
                track_count=42,
                visibility="private",
                artwork=Artwork(_ART),
            )
        ],
        [
            LikedTrack(
                video_id="5NV6Rdv1a3I",
                title="Get Lucky",
                artist=ArtistCredit(name="Daft Punk"),
                duration_seconds=248,
                artwork=Artwork(_ART),
            )
        ],
    )


def test_should_ask_youtube_data_for_the_account_with_its_token() -> None:
    google = _Google(_one_page([], []))

    google.library().library("ya29.access")

    playlists, videos = google.sent
    assert playlists.url.path == "/youtube/v3/playlists"
    assert dict(playlists.url.params) == {
        "part": "snippet,contentDetails,status",
        "mine": "true",
        "maxResults": "50",
    }
    assert videos.url.path == "/youtube/v3/videos"
    assert dict(videos.url.params) == {
        "part": "snippet,contentDetails",
        "myRating": "like",
        "maxResults": "50",
    }
    assert {request.headers["authorization"] for request in google.sent} == {"Bearer ya29.access"}


def test_should_follow_the_next_pages() -> None:
    google = _Google(
        {
            "playlists": [
                {"items": [_PLAYLIST], "nextPageToken": "1"},
                {"items": [{**_PLAYLIST, "id": "PLother"}]},
            ],
            "videos": [{"items": [_SONG], "nextPageToken": "1"}, {"items": [_SONG]}],
        }
    )

    library = google.library().library("ya29.access")

    assert isinstance(library, Library)
    assert [p.playlist_id for p in library.playlists] == ["PLGfGJFH5ltY8", "PLother"]
    assert len(library.liked_tracks) == 2
    assert google.sent[1].url.params["pageToken"] == "1"


def test_should_stop_after_the_last_page_it_may_read() -> None:
    endless = [{"items": [_VLOG], "nextPageToken": str(index + 1)} for index in range(120)]
    google = _Google({"playlists": [{"items": []}], "videos": endless})

    google.library().library("ya29.access")

    # 5 000 titres aimés au plus, en pages de 50.
    assert len(google.sent) == 1 + 100


def test_should_keep_only_the_liked_music() -> None:
    google = _Google(_one_page([], [_VLOG, _SONG]))

    library = google.library().library("ya29.access")

    assert isinstance(library, Library)
    assert [track.title for track in library.liked_tracks] == ["Get Lucky"]


@pytest.mark.parametrize(
    "broken",
    [
        {**_PLAYLIST, "id": "bad id!"},
        {**_PLAYLIST, "status": {"privacyStatus": "secret"}},
        {**_PLAYLIST, "snippet": {"title": ""}},
        {**_PLAYLIST, "contentDetails": {"itemCount": -1}},
        "not an object",
    ],
)
def test_should_skip_a_malformed_playlist(broken: object) -> None:
    google = _Google(_one_page([broken, _PLAYLIST], []))

    library = google.library().library("ya29.access")

    assert isinstance(library, Library)
    assert [p.playlist_id for p in library.playlists] == ["PLGfGJFH5ltY8"]


@pytest.mark.parametrize(
    "broken",
    [
        {**_SONG, "id": "short"},
        {**_SONG, "snippet": {**_SONG["snippet"], "title": ""}},
        {**_SONG, "contentDetails": {}},
    ],
)
def test_should_skip_a_malformed_liked_track(broken: object) -> None:
    google = _Google(_one_page([], [broken, _SONG]))

    library = google.library().library("ya29.access")

    assert isinstance(library, Library)
    assert [t.video_id for t in library.liked_tracks] == ["5NV6Rdv1a3I"]


def test_should_keep_a_track_without_duration_artwork_or_artist() -> None:
    bare = {
        "id": "5NV6Rdv1a3I",
        "snippet": {"title": "Get Lucky", "categoryId": "10"},
        "contentDetails": {"duration": "P0D"},
    }
    google = _Google(_one_page([], [bare]))

    library = google.library().library("ya29.access")

    assert isinstance(library, Library)
    assert library.liked_tracks == (LikedTrack(video_id="5NV6Rdv1a3I", title="Get Lucky"),)


def test_should_ignore_artwork_served_outside_google() -> None:
    elsewhere = {
        **_PLAYLIST,
        "snippet": {"title": "X", "thumbnails": {"high": {"url": "https://evil.example/a.jpg"}}},
    }
    google = _Google(_one_page([elsewhere], []))

    library = google.library().library("ya29.access")

    assert isinstance(library, Library)
    assert library.playlists[0].artwork is None


def test_should_report_a_rejected_token_when_google_answers_401() -> None:
    google = _Google(_one_page([], []), status=401)

    assert google.library().library("ya29.expired") == TokenRejected()


@pytest.mark.parametrize(
    ("status", "page"),
    [
        (403, {"error": {"errors": [{"reason": "quotaExceeded"}]}}),
        (500, {}),
        (200, {"items": "nope"}),
    ],
)
def test_should_fail_technically_when_youtube_answers_unexpectedly(
    status: int, page: object
) -> None:
    google = _Google({"playlists": [page]}, status=status)  # type: ignore[list-item]

    with pytest.raises(OAuthUnavailableError) as error:
        google.library().library("ya29.access")

    assert "ya29" not in str(error.value)


def test_should_name_the_google_reason() -> None:
    page = {"error": {"errors": [{"reason": "quotaExceeded"}]}}
    google = _Google({"playlists": [page]}, status=403)

    with pytest.raises(OAuthUnavailableError, match="quotaExceeded"):
        google.library().library("ya29.access")


def test_should_fail_technically_when_youtube_is_unreachable() -> None:
    def handler(request: httpx2.Request) -> httpx2.Response:
        raise httpx2.ConnectError("unreachable", request=request)

    library = YouTubeLibrary(httpx2.Client(transport=httpx2.MockTransport(handler)))

    with pytest.raises(OAuthUnavailableError):
        library.library("ya29.access")
