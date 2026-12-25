from typing import Any

import httpx2
import pytest

from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import ArtistCredit, Artwork, CatalogItemNotFound
from ytmusic_server.domain.library import LibraryPlaylist, PlaylistPage, PlaylistTrack
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.youtube_playlists import YouTubePlaylists

_ART = "https://i.ytimg.com/vi/5NV6Rdv1a3I/maxresdefault.jpg"
_ID = "PLGfGJFH5ltY8"
_PLAYLIST: dict[str, Any] = {
    "id": _ID,
    "snippet": {"title": "Pour courir", "thumbnails": {"maxres": {"url": _ART}}},
    "contentDetails": {"itemCount": 3},
    "status": {"privacyStatus": "private"},
}


def _item(video_id: str, title: str, channel: str | None = "Daft Punk - Topic") -> dict[str, Any]:
    snippet: dict[str, Any] = {"title": title, "thumbnails": {"high": {"url": _ART}}}
    if channel is not None:
        snippet["videoOwnerChannelTitle"] = channel
    return {
        "id": f"row-{video_id}",
        "snippet": snippet,
        "contentDetails": {"videoId": video_id},
    }


def _video(video_id: str, duration: str = "PT4M8S") -> dict[str, Any]:
    return {"id": video_id, "contentDetails": {"duration": duration}}


_LUCKY = _item("5NV6Rdv1a3I", "Get Lucky")
_GONE = _item("aaaaaaaaaaa", "Deleted video", channel=None)
_GIVE = _item("IluRBvnYMoY", "Give Life Back")

type Pages = dict[str, list[dict[str, Any]]]


class _Google:
    """Faux Google : sert les pages de chaque ressource, dans l'ordre, et note les requêtes."""

    def __init__(self, pages: Pages, statuses: dict[str, int] | None = None) -> None:
        self._pages = pages
        self._statuses = statuses or {}
        self.sent: list[httpx2.Request] = []

    def handle(self, request: httpx2.Request) -> httpx2.Response:
        self.sent.append(request)
        resource = request.url.path.rsplit("/", 1)[-1]
        if resource == "videos":
            # videos.list rend les vidéos demandées qui existent encore.
            asked = request.url.params["id"].split(",")
            known = {video["id"]: video for video in self._pages.get("videos", [])}
            page = {"items": [known[video_id] for video_id in asked if video_id in known]}
            return httpx2.Response(self._statuses.get(resource, 200), json=page)
        token = request.url.params.get("pageToken")
        page = self._pages.get(resource, [{}])[int(token) if token else 0]
        return httpx2.Response(self._statuses.get(resource, 200), json=page)

    def playlists(self) -> YouTubePlaylists:
        return YouTubePlaylists(httpx2.Client(transport=httpx2.MockTransport(self.handle)))


def _google(items: list[Any], videos: list[Any], statuses: dict[str, int] | None = None) -> _Google:
    return _Google(
        {
            "playlists": [{"items": [_PLAYLIST]}],
            "playlistItems": [{"items": items}],
            "videos": videos,
        },
        statuses,
    )


def test_should_read_the_playlist_and_its_tracks_in_order() -> None:
    google = _google([_GIVE, _LUCKY], [_video("5NV6Rdv1a3I"), _video("IluRBvnYMoY", "PT4M35S")])

    page = google.playlists().playlist("ya29.access", _ID)

    assert page == PlaylistPage.of(
        LibraryPlaylist(
            playlist_id=_ID,
            title="Pour courir",
            track_count=3,
            visibility="private",
            artwork=Artwork(_ART),
        ),
        [
            PlaylistTrack(
                video_id="IluRBvnYMoY",
                item_id="row-IluRBvnYMoY",
                title="Give Life Back",
                artist=ArtistCredit(name="Daft Punk"),
                duration_seconds=275,
                artwork=Artwork(_ART),
            ),
            PlaylistTrack(
                video_id="5NV6Rdv1a3I",
                item_id="row-5NV6Rdv1a3I",
                title="Get Lucky",
                artist=ArtistCredit(name="Daft Punk"),
                duration_seconds=248,
                artwork=Artwork(_ART),
            ),
        ],
    )


def test_should_ask_youtube_data_with_the_token_of_the_account() -> None:
    google = _google([_LUCKY], [_video("5NV6Rdv1a3I")])

    google.playlists().playlist("ya29.access", _ID)

    playlist, items, videos = google.sent
    assert dict(playlist.url.params) == {
        "part": "snippet,contentDetails,status",
        "id": _ID,
        "maxResults": "50",
    }
    assert dict(items.url.params) == {
        "part": "snippet,contentDetails",
        "playlistId": _ID,
        "maxResults": "50",
    }
    assert dict(videos.url.params) == {
        "part": "contentDetails",
        "id": "5NV6Rdv1a3I",
        "maxResults": "50",
    }
    assert {request.headers["authorization"] for request in google.sent} == {"Bearer ya29.access"}


def test_should_leave_out_the_videos_that_are_gone() -> None:
    google = _google([_LUCKY, _GONE, _GIVE], [_video("5NV6Rdv1a3I"), _video("IluRBvnYMoY")])

    page = google.playlists().playlist("ya29.access", _ID)

    assert isinstance(page, PlaylistPage)
    assert [track.title for track in page.tracks] == ["Get Lucky", "Give Life Back"]
    assert page.playlist.track_count == 3


def test_should_keep_a_track_listed_twice() -> None:
    google = _google([_LUCKY, _LUCKY], [_video("5NV6Rdv1a3I")])

    page = google.playlists().playlist("ya29.access", _ID)

    assert isinstance(page, PlaylistPage)
    assert len(page.tracks) == 2


def test_should_follow_the_next_pages_and_ask_durations_page_by_page() -> None:
    google = _Google(
        {
            "playlists": [{"items": [_PLAYLIST]}],
            "playlistItems": [{"items": [_LUCKY], "nextPageToken": "1"}, {"items": [_GIVE]}],
            "videos": [_video("5NV6Rdv1a3I"), _video("IluRBvnYMoY")],
        }
    )

    page = google.playlists().playlist("ya29.access", _ID)

    assert isinstance(page, PlaylistPage)
    assert [track.video_id for track in page.tracks] == ["5NV6Rdv1a3I", "IluRBvnYMoY"]
    resources = [request.url.path.rsplit("/", 1)[-1] for request in google.sent]
    # Les durées sont lues à côté, pendant que les pages se suivent.
    assert [name for name in resources if name != "videos"] == [
        "playlists",
        "playlistItems",
        "playlistItems",
    ]
    assert resources.count("videos") == 2


def test_should_stop_after_the_last_page_it_may_read() -> None:
    endless = [{"items": [_LUCKY], "nextPageToken": str(index + 1)} for index in range(130)]
    google = _Google(
        {
            "playlists": [{"items": [_PLAYLIST]}],
            "playlistItems": endless,
            "videos": [_video("5NV6Rdv1a3I")],
        }
    )

    page = google.playlists().playlist("ya29.access", _ID)

    assert isinstance(page, PlaylistPage)
    assert len(page.tracks) == 100


def test_should_not_ask_durations_for_an_empty_page() -> None:
    google = _google([], [])

    page = google.playlists().playlist("ya29.access", _ID)

    assert isinstance(page, PlaylistPage)
    assert page.tracks == ()
    assert len(google.sent) == 2


@pytest.mark.parametrize(
    "broken",
    [
        {"id": "a", "snippet": {"title": "X"}, "contentDetails": {"videoId": "short"}},
        {"id": "a", "snippet": {"title": ""}, "contentDetails": {"videoId": "5NV6Rdv1a3I"}},
        {"snippet": {"title": "X"}, "contentDetails": {"videoId": "5NV6Rdv1a3I"}},
        "not an object",
    ],
)
def test_should_skip_a_malformed_item(broken: object) -> None:
    google = _google([broken, _GIVE], [_video("5NV6Rdv1a3I"), _video("IluRBvnYMoY")])

    page = google.playlists().playlist("ya29.access", _ID)

    assert isinstance(page, PlaylistPage)
    assert [track.video_id for track in page.tracks] == ["IluRBvnYMoY"]


def test_should_keep_a_track_without_duration_or_artist() -> None:
    bare = {
        "id": "row-5NV6Rdv1a3I",
        "snippet": {"title": "Get Lucky"},
        "contentDetails": {"videoId": "5NV6Rdv1a3I"},
    }
    google = _google([bare], [_video("5NV6Rdv1a3I", "P0D")])

    page = google.playlists().playlist("ya29.access", _ID)

    assert isinstance(page, PlaylistPage)
    assert page.tracks == (
        PlaylistTrack(video_id="5NV6Rdv1a3I", item_id="row-5NV6Rdv1a3I", title="Get Lucky"),
    )


def test_should_not_find_a_playlist_the_account_cannot_see() -> None:
    google = _Google({"playlists": [{"items": []}]})

    assert google.playlists().playlist("ya29.access", _ID) == CatalogItemNotFound()
    assert len(google.sent) == 1


def test_should_not_find_a_playlist_youtube_does_not_know() -> None:
    google = _google([], [], {"playlistItems": 404})

    assert google.playlists().playlist("ya29.access", _ID) == CatalogItemNotFound()


def test_should_report_a_rejected_token_when_google_answers_401() -> None:
    google = _google([], [], {"playlists": 401})

    assert google.playlists().playlist("ya29.expired", _ID) == TokenRejected()


@pytest.mark.parametrize("resource", ["playlists", "playlistItems", "videos"])
def test_should_fail_technically_when_youtube_answers_unexpectedly(resource: str) -> None:
    google = _google([_LUCKY], [_video("5NV6Rdv1a3I")], {resource: 500})

    with pytest.raises(OAuthUnavailableError) as error:
        google.playlists().playlist("ya29.access", _ID)

    assert "ya29" not in str(error.value)


@pytest.mark.parametrize(
    ("snippet", "description"),
    [({"description": "Le dimanche"}, "Le dimanche"), ({}, "")],
)
def test_should_read_the_description(snippet: dict[str, str], description: str) -> None:
    google = _google([], [])
    playlist = _PLAYLIST | {"snippet": _PLAYLIST["snippet"] | snippet}
    google._pages["playlists"] = [{"items": [playlist]}]

    page = google.playlists().playlist("ya29.access", _ID)

    assert isinstance(page, PlaylistPage)
    assert page.description == description
