"""Le serveur tient le contrat : mêmes routes, et chaque réponse documentée est provoquée puis
validée (statut, en-têtes, type de contenu, corps)."""

from collections.abc import Callable
from dataclasses import dataclass
from typing import Any

import pytest
from fastapi import FastAPI
from fastapi.routing import APIRoute, iter_route_contexts
from fastapi.testclient import TestClient

from tests.contract.contract import assert_conforms, operation, operations
from tests.fakes import (
    AUDIO,
    GRANT,
    FakeCatalog,
    FakeCredits,
    FakeDirectory,
    FakeGateway,
    FakeLibrary,
    FakeLyrics,
    FakePlaylists,
    FakePlaylistWriter,
    FakePortraits,
    FakeRadios,
    FakeRatings,
    FakeStreamFetcher,
    FakeStreamResolver,
    FakeVerifier,
    FakeVersionProvider,
)
from tests.playlist_fakes import FakePlaylistTracks
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.account import AccountProfile, NoChannel, TokenRejected
from ytmusic_server.domain.catalog import (
    AlbumPage,
    AlbumResult,
    AlbumTrack,
    ArtistCredit,
    ArtistPage,
    ArtistResult,
    Artwork,
    CatalogItemNotFound,
    PlaylistResult,
    SearchResults,
    SearchSuggestions,
    TrackResult,
)
from ytmusic_server.domain.library import (
    Library,
    LibraryPlaylist,
    LikedTrack,
    PlaylistPage,
    PlaylistTrack,
    Rated,
)
from ytmusic_server.domain.lyrics import Lyrics, LyricsLine, LyricsLookup, TrackLyrics
from ytmusic_server.domain.oauth import Granted, PollStatus, RefreshRejected
from ytmusic_server.domain.playlist_edits import (
    ImageRefused,
    ImageSet,
    PlaylistEdited,
    PlaylistRefused,
)
from ytmusic_server.domain.radio import Radio, RadioLookup
from ytmusic_server.domain.streams import Resolution, TrackUnavailable, YouTubeBlockedError

_CREATED = LibraryPlaylist("PLGfGJFH5ltY8xQ3", "Road trip", 0, "private")
_DRAFT = {"title": "Road trip", "description": "", "visibility": "private"}
_KEY = {"Idempotency-Key": "3f6c2b9e-8a1d-4c5e-9b7a-2d4e6f8a0b1c"}
_PNG = b"\x89PNG\r\n\x1a\n" + b"\x00" * 24
_PNG_TYPE = {"Content-Type": "image/png"}
_CHANNEL = AccountProfile(channel_id="UCuAXFkgsw1L7xaCfnd5JJOw", name="Léa")
_BEARER = {"Authorization": "Bearer ya29.access"}


class _BrokenGateway(FakeGateway):
    """Panne imprévue (bogue), qui doit finir en 500 sans détail."""

    def request_device_code(self) -> Any:  # noqa: ANN401 — lève toujours
        raise RuntimeError("boom")


@dataclass(frozen=True, slots=True)
class Scenario:
    operation_id: str
    status: int
    app: Callable[[], FastAPI]
    body: object = None
    headers: dict[str, str] | None = None
    params: dict[str, str] | None = None
    path_params: dict[str, str] | None = None


def _gateway(**kwargs: Any) -> Callable[[], FastAPI]:  # noqa: ANN401
    return lambda: create_app(FakeVersionProvider(), oauth_gateway=FakeGateway(**kwargs))


def _directory(outcome: object) -> Callable[[], FastAPI]:
    return lambda: create_app(account_directory=FakeDirectory(outcome), env={})  # type: ignore[arg-type]


def _library(outcome: object) -> Callable[[], FastAPI]:
    return lambda: create_app(
        account_library=FakeLibrary(outcome),  # type: ignore[arg-type]
        track_credits=FakeCredits(),
        artist_portraits=FakePortraits(),
        env={},
    )


def _playlists(outcome: object) -> Callable[[], FastAPI]:
    return lambda: create_app(
        account_playlists=FakePlaylists(outcome),  # type: ignore[arg-type]
        track_credits=FakeCredits(),
        artist_portraits=FakePortraits(),
        env={},
    )


def _writer(
    *, created: object = _CREATED, edited: object = PlaylistEdited(), image: object = ImageSet()
) -> Callable[[], FastAPI]:
    writer = FakePlaylistWriter(created=created, edited=edited, image=image)  # type: ignore[arg-type]
    return lambda: create_app(playlist_writer=writer, env={})


def _tracks(outcome: object) -> Callable[[], FastAPI]:
    return lambda: create_app(playlist_tracks=FakePlaylistTracks(outcome), env={})  # type: ignore[arg-type]


def _ratings(outcome: object) -> Callable[[], FastAPI]:
    return lambda: create_app(account_ratings=FakeRatings(outcome), env={})  # type: ignore[arg-type]


def _catalog(
    outcome: SearchResults | None, *, accepted: bool | None = True
) -> Callable[[], FastAPI]:
    return lambda: create_app(
        catalog=FakeCatalog(outcome), token_verifier=FakeVerifier(accepted=accepted), env={}
    )


def _suggestions(
    outcome: SearchSuggestions | None, *, accepted: bool | None = True
) -> Callable[[], FastAPI]:
    return lambda: create_app(
        catalog=FakeCatalog(suggestions=outcome),
        token_verifier=FakeVerifier(accepted=accepted),
        env={},
    )


def _pages(*, found: bool = True, accepted: bool | None = True) -> Callable[[], FastAPI]:
    album = _ALBUM_PAGE if found else CatalogItemNotFound()
    artist = _ARTIST_PAGE if found else CatalogItemNotFound()
    return lambda: create_app(
        catalog=FakeCatalog(album=album, artist=artist),
        token_verifier=FakeVerifier(accepted=accepted),
        env={},
    )


def _radio(outcome: RadioLookup | None, *, accepted: bool | None = True) -> Callable[[], FastAPI]:
    return lambda: create_app(
        radios=FakeRadios(outcome), token_verifier=FakeVerifier(accepted=accepted), env={}
    )


def _lyrics(outcome: LyricsLookup | None, *, accepted: bool = True) -> Callable[[], FastAPI]:
    return lambda: create_app(
        lyrics=FakeLyrics(outcome), token_verifier=FakeVerifier(accepted=accepted), env={}
    )


def _streams(
    outcome: Resolution | Exception | None = AUDIO,
    *,
    accepted: bool | None = True,
    available: bool = True,
) -> Callable[[], FastAPI]:
    return lambda: create_app(
        token_verifier=FakeVerifier(accepted=accepted),
        stream_resolver=FakeStreamResolver(outcome),
        stream_fetcher=FakeStreamFetcher(available=available),
        env={},
    )


_ART = Artwork("https://yt3.googleusercontent.com/N55arCGj=w544-h544-l90-rj")
_CREDIT = ArtistCredit(name="Daft Punk", artist_id="UCRr1xG_2WIDs18a6cIiCxeA")
_FOUND = SearchResults(
    (
        ArtistResult(artist_id="UCRr1xG_2WIDs18a6cIiCxeA", name="Daft Punk", artwork=_ART),
        TrackResult(video_id="khnokW3Mw24", title="Instant Crush", type="song", artists=(_CREDIT,)),
        TrackResult(video_id="4whD6uAryMs", title="Digital Love", type="video", artwork=_ART),
        AlbumResult(album_id="MPREb_K8qWMWVqXGi", title="RAM", year=2013, artwork=_ART),
        PlaylistResult(playlist_id="PLGfGJFH5ltY8", title="daft punk", author="Léa"),
    )
)
_Q = {"q": "daft punk"}
_LIBRARY = Library.of(
    [
        LibraryPlaylist(
            playlist_id="PLGfGJFH5ltY8",
            title="Pour courir",
            track_count=42,
            visibility="private",
            artwork=Artwork("https://i.ytimg.com/vi/5NV6Rdv1a3I/maxresdefault.jpg"),
        )
    ],
    [
        LikedTrack(
            video_id="5NV6Rdv1a3I",
            title="Get Lucky",
            artist=ArtistCredit(name="Daft Punk"),
            duration_seconds=248,
        )
    ],
)
_PL = {"playlistId": "PLGfGJFH5ltY8"}
_PLAYLIST = PlaylistPage.of(
    _LIBRARY.playlists[0],
    [
        PlaylistTrack(
            video_id="5NV6Rdv1a3I",
            item_id="row-5NV6Rdv1a3I",
            title="Get Lucky",
            artist=ArtistCredit(name="Daft Punk"),
            duration_seconds=248,
            artwork=Artwork("https://i.ytimg.com/vi/5NV6Rdv1a3I/maxresdefault.jpg"),
        ),
        PlaylistTrack(video_id="IluRBvnYMoY", item_id="row-IluRBvnYMoY", title="Give Life Back"),
    ],
)
_ALBUM_PAGE = AlbumPage(
    album_id="MPREb_K8qWMWVqXGi",
    title="Random Access Memories",
    artists=(_CREDIT,),
    year=2013,
    artwork=_ART,
    tracks=(
        AlbumTrack(video_id="IluRBvnYMoY", title="Give Life Back", track_number=1),
        AlbumTrack(video_id="5NV6Rdv1a3I", title="Get Lucky", explicit=True),
    ),
)
_ARTIST_PAGE = ArtistPage(
    artist_id="UCRr1xG_2WIDs18a6cIiCxeA",
    name="Daft Punk",
    description="Duo.",
    artwork=_ART,
    top_tracks=(TrackResult(video_id="khnokW3Mw24", title="Instant Crush", type="song"),),
    albums=(AlbumResult(album_id="MPREb_K8qWMWVqXGi", title="RAM", year=2013, artwork=_ART),),
)
_RADIO = Radio((TrackResult(video_id="khnokW3Mw24", title="Instant Crush", type="song"),))
_LYRICS = Lyrics((LyricsLine("A made-up line", 0), LyricsLine("Another", 950)), "Source: Example")
_VERSES = Lyrics((LyricsLine("A made-up line"), LyricsLine(""), LyricsLine("Another")), None)
_ALBUM = {"albumId": "MPREb_K8qWMWVqXGi"}
_ARTIST = {"artistId": "UCRr1xG_2WIDs18a6cIiCxeA"}
_SUGGEST = "suggestSearches"
_SUGGESTED = SearchSuggestions.of(["daft punk", "daft punk get lucky"])
_TRACK = {"videoId": "khnokW3Mw24"}
_STREAM = "streamTrackAudio"
_PREPARE = "prepareTrackAudio"
_UNCONFIGURED = lambda: create_app(env={})  # noqa: E731
_DOWN = _gateway(unavailable=True)
_POLL = {"deviceCode": "AH-device"}
_REFRESH = {"refreshToken": "1//refresh"}
_REVOKE = {"token": "1//refresh"}

SCENARIOS = [
    Scenario("getHealth", 200, _gateway()),
    Scenario("getServiceInfo", 200, _gateway()),
    Scenario("startDeviceSignIn", 200, _gateway()),
    Scenario("startDeviceSignIn", 502, _DOWN),
    Scenario("startDeviceSignIn", 503, _UNCONFIGURED),
    Scenario("startDeviceSignIn", 500, lambda: create_app(oauth_gateway=_BrokenGateway())),
    Scenario("pollDeviceSignIn", 200, _gateway(poll=PollStatus.PENDING), _POLL),
    Scenario("pollDeviceSignIn", 200, _gateway(poll=Granted(GRANT)), _POLL),
    Scenario("pollDeviceSignIn", 422, _gateway(), {}),
    Scenario("pollDeviceSignIn", 422, _gateway(), {"deviceCode": "bad code"}),
    Scenario("pollDeviceSignIn", 422, _gateway(), {**_POLL, "extra": 1}),
    Scenario("pollDeviceSignIn", 422, _gateway(), "not json"),
    Scenario("pollDeviceSignIn", 502, _DOWN, _POLL),
    Scenario("pollDeviceSignIn", 503, _UNCONFIGURED, _POLL),
    Scenario("refreshAccessToken", 200, _gateway(), _REFRESH),
    Scenario("refreshAccessToken", 401, _gateway(refresh=RefreshRejected()), _REFRESH),
    Scenario("refreshAccessToken", 422, _gateway(), {"refreshToken": ""}),
    Scenario("refreshAccessToken", 502, _DOWN, _REFRESH),
    Scenario("refreshAccessToken", 503, _UNCONFIGURED, _REFRESH),
    Scenario("revokeToken", 204, _gateway(), _REVOKE),
    Scenario("revokeToken", 422, _gateway(), None),
    Scenario("revokeToken", 502, _DOWN, _REVOKE),
    Scenario("revokeToken", 503, _UNCONFIGURED, _REVOKE),
    Scenario("getCurrentAccount", 200, _directory(_CHANNEL), headers=_BEARER),
    Scenario("getCurrentAccount", 401, _directory(_CHANNEL), headers={}),
    Scenario("getCurrentAccount", 401, _directory(TokenRejected()), headers=_BEARER),
    Scenario("getCurrentAccount", 409, _directory(NoChannel()), headers=_BEARER),
    Scenario("getCurrentAccount", 502, _directory(None), headers=_BEARER),
    Scenario("getLibrary", 200, _library(_LIBRARY), headers=_BEARER),
    Scenario("getLibrary", 200, _library(Library.of([], [])), headers=_BEARER),
    Scenario("getLibrary", 401, _library(_LIBRARY), headers={}),
    Scenario("getLibrary", 401, _library(TokenRejected()), headers=_BEARER),
    Scenario("getLibrary", 502, _library(None), headers=_BEARER),
    Scenario("getPlaylist", 200, _playlists(_PLAYLIST), headers=_BEARER, path_params=_PL),
    Scenario("getPlaylist", 401, _playlists(_PLAYLIST), headers={}, path_params=_PL),
    Scenario("getPlaylist", 401, _playlists(TokenRejected()), headers=_BEARER, path_params=_PL),
    Scenario(
        "getPlaylist", 404, _playlists(CatalogItemNotFound()), headers=_BEARER, path_params=_PL
    ),
    Scenario(
        "getPlaylist",
        422,
        _playlists(_PLAYLIST),
        headers=_BEARER,
        path_params={"playlistId": "a"},
    ),
    Scenario("getPlaylist", 502, _playlists(None), headers=_BEARER, path_params=_PL),
    *[
        Scenario("createPlaylist", status, app, body=_DRAFT, headers=headers)
        for status, app, headers in [
            (201, _writer(), _BEARER | _KEY),
            (401, _writer(), _KEY),
            (401, _writer(created=TokenRejected()), _BEARER | _KEY),
            (409, _writer(created=PlaylistRefused()), _BEARER | _KEY),
            (422, _writer(), _BEARER),
            (502, _writer(created=None), _BEARER | _KEY),
        ]
    ],
    *[
        Scenario(
            operation,
            status,
            app,
            body=body,
            headers=headers,
            path_params={"playlistId": playlist_id},
        )
        for operation, body in [("updatePlaylist", _DRAFT), ("deletePlaylist", None)]
        for status, app, headers, playlist_id in [
            (204, _writer(), _BEARER, "PLGfGJFH5ltY8"),
            (401, _writer(), {}, "PLGfGJFH5ltY8"),
            (401, _writer(edited=TokenRejected()), _BEARER, "PLGfGJFH5ltY8"),
            (404, _writer(edited=CatalogItemNotFound()), _BEARER, "PLGfGJFH5ltY8"),
            (409, _writer(edited=PlaylistRefused()), _BEARER, "PLGfGJFH5ltY8"),
            (422, _writer(), _BEARER, "x"),
            (502, _writer(edited=None), _BEARER, "PLGfGJFH5ltY8"),
        ]
    ],
    *[
        Scenario(
            operation,
            status,
            app,
            body=body,
            headers=headers,
            path_params={"playlistId": "PLGfGJFH5ltY8", "videoId": video_id},
        )
        for operation, body in [
            ("addPlaylistTrack", None),
            ("removePlaylistTrack", None),
            (
                "movePlaylistTrack",
                {"itemId": "UEx1", "after": {"videoId": "IluRBvnYMoY", "itemId": "UEx2"}},
            ),
        ]
        for status, app, headers, video_id in [
            (204, _tracks(PlaylistEdited()), _BEARER, "5NV6Rdv1a3I"),
            (401, _tracks(PlaylistEdited()), {}, "5NV6Rdv1a3I"),
            (401, _tracks(TokenRejected()), _BEARER, "5NV6Rdv1a3I"),
            (404, _tracks(CatalogItemNotFound()), _BEARER, "5NV6Rdv1a3I"),
            (409, _tracks(PlaylistRefused()), _BEARER, "5NV6Rdv1a3I"),
            (422, _tracks(PlaylistEdited()), _BEARER, "x"),
            (502, _tracks(None), _BEARER, "5NV6Rdv1a3I"),
        ]
    ],
    *[
        Scenario(
            "setPlaylistImage",
            status,
            app,
            body=body,
            headers=headers,
            path_params={"playlistId": playlist_id},
        )
        for status, app, body, headers, playlist_id in [
            (204, _writer(), _PNG, _BEARER | _PNG_TYPE, "PLGfGJFH5ltY8xQ3"),
            (401, _writer(), _PNG, _PNG_TYPE, "PLGfGJFH5ltY8xQ3"),
            (401, _writer(image=TokenRejected()), _PNG, _BEARER | _PNG_TYPE, "PLGfGJFH5ltY8xQ3"),
            (
                404,
                _writer(image=CatalogItemNotFound()),
                _PNG,
                _BEARER | _PNG_TYPE,
                "PLGfGJFH5ltY8xQ3",
            ),
            (
                409,
                _writer(),
                b"GIF89a",
                _BEARER | {"Content-Type": "image/gif"},
                "PLGfGJFH5ltY8xQ3",
            ),
            (409, _writer(image=ImageRefused()), _PNG, _BEARER | _PNG_TYPE, "PLGfGJFH5ltY8xQ3"),
            (422, _writer(), _PNG, _BEARER | _PNG_TYPE, "x"),
            (502, _writer(image=None), _PNG, _BEARER | _PNG_TYPE, "PLGfGJFH5ltY8xQ3"),
        ]
    ],
    Scenario("likeTrack", 204, _ratings(Rated()), headers=_BEARER, path_params=_TRACK),
    Scenario("likeTrack", 401, _ratings(Rated()), headers={}, path_params=_TRACK),
    Scenario("likeTrack", 401, _ratings(TokenRejected()), headers=_BEARER, path_params=_TRACK),
    Scenario(
        "likeTrack", 404, _ratings(CatalogItemNotFound()), headers=_BEARER, path_params=_TRACK
    ),
    Scenario(
        "likeTrack", 422, _ratings(Rated()), headers=_BEARER, path_params={"videoId": "short"}
    ),
    Scenario("likeTrack", 502, _ratings(None), headers=_BEARER, path_params=_TRACK),
    Scenario("unlikeTrack", 204, _ratings(Rated()), headers=_BEARER, path_params=_TRACK),
    Scenario("unlikeTrack", 401, _ratings(Rated()), headers={}, path_params=_TRACK),
    Scenario("unlikeTrack", 401, _ratings(TokenRejected()), headers=_BEARER, path_params=_TRACK),
    Scenario(
        "unlikeTrack", 404, _ratings(CatalogItemNotFound()), headers=_BEARER, path_params=_TRACK
    ),
    Scenario(
        "unlikeTrack", 422, _ratings(Rated()), headers=_BEARER, path_params={"videoId": "short"}
    ),
    Scenario("unlikeTrack", 502, _ratings(None), headers=_BEARER, path_params=_TRACK),
    *[
        Scenario(operation, status, app, headers=headers, path_params={name: seed or known})
        for operation, name, known in [
            ("getTrackRadio", "videoId", "khnokW3Mw24"),
            ("getArtistRadio", "artistId", "UCRr1xG_2WIDs18a6cIiCxeA"),
        ]
        for status, app, headers, seed in [
            (200, _radio(_RADIO), _BEARER, None),
            (401, _radio(_RADIO), {}, None),
            (401, _radio(_RADIO, accepted=False), _BEARER, None),
            (404, _radio(CatalogItemNotFound()), _BEARER, None),
            (422, _radio(_RADIO), _BEARER, "x"),
            (502, _radio(None), _BEARER, None),
            (503, _UNCONFIGURED, _BEARER, None),
        ]
    ],
    *[
        Scenario("getTrackLyrics", status, app, headers=headers, path_params={"videoId": video_id})
        for status, app, headers, video_id in [
            (200, _lyrics(TrackLyrics(_LYRICS, None)), _BEARER, "khnokW3Mw24"),
            (200, _lyrics(TrackLyrics(_VERSES, None)), _BEARER, "khnokW3Mw24"),
            (401, _lyrics(TrackLyrics(_LYRICS, None)), {}, "khnokW3Mw24"),
            (401, _lyrics(TrackLyrics(_LYRICS, None), accepted=False), _BEARER, "khnokW3Mw24"),
            (404, _lyrics(CatalogItemNotFound()), _BEARER, "khnokW3Mw24"),
            (422, _lyrics(TrackLyrics(_LYRICS, None)), _BEARER, "x"),
            (502, _lyrics(None), _BEARER, "khnokW3Mw24"),
            (503, _UNCONFIGURED, _BEARER, "khnokW3Mw24"),
        ]
    ],
    Scenario("searchCatalog", 200, _catalog(_FOUND), headers=_BEARER, params=_Q),
    Scenario("searchCatalog", 200, _catalog(SearchResults(())), headers=_BEARER, params=_Q),
    Scenario("searchCatalog", 401, _catalog(_FOUND), headers={}, params=_Q),
    Scenario("searchCatalog", 401, _catalog(_FOUND, accepted=False), headers=_BEARER, params=_Q),
    Scenario("searchCatalog", 502, _catalog(_FOUND, accepted=None), headers=_BEARER, params=_Q),
    Scenario(
        "searchCatalog",
        503,
        lambda: create_app(catalog=FakeCatalog(_FOUND), env={}),
        headers=_BEARER,
        params=_Q,
    ),
    Scenario("searchCatalog", 422, _catalog(_FOUND), headers=_BEARER, params={}),
    Scenario(
        "searchCatalog", 422, _catalog(_FOUND), headers=_BEARER, params={"q": "x", "filter": "y"}
    ),
    Scenario("searchCatalog", 502, _catalog(None), headers=_BEARER, params=_Q),
    Scenario(_SUGGEST, 200, _suggestions(_SUGGESTED), headers=_BEARER, params=_Q),
    Scenario(_SUGGEST, 200, _suggestions(SearchSuggestions(())), headers=_BEARER, params=_Q),
    Scenario(_SUGGEST, 401, _suggestions(_SUGGESTED), headers={}, params=_Q),
    Scenario(_SUGGEST, 401, _suggestions(_SUGGESTED, accepted=False), headers=_BEARER, params=_Q),
    Scenario(_SUGGEST, 422, _suggestions(_SUGGESTED), headers=_BEARER, params={}),
    Scenario(_SUGGEST, 502, _suggestions(None), headers=_BEARER, params=_Q),
    Scenario(
        _SUGGEST,
        503,
        lambda: create_app(catalog=FakeCatalog(suggestions=_SUGGESTED), env={}),
        headers=_BEARER,
        params=_Q,
    ),
    Scenario("getAlbum", 200, _pages(), headers=_BEARER, path_params=_ALBUM),
    Scenario("getAlbum", 401, _pages(), headers={}, path_params=_ALBUM),
    Scenario("getAlbum", 401, _pages(accepted=False), headers=_BEARER, path_params=_ALBUM),
    Scenario("getAlbum", 404, _pages(found=False), headers=_BEARER, path_params=_ALBUM),
    Scenario("getAlbum", 422, _pages(), headers=_BEARER, path_params={"albumId": "nope"}),
    Scenario("getAlbum", 502, _pages(accepted=None), headers=_BEARER, path_params=_ALBUM),
    Scenario("getAlbum", 503, lambda: create_app(env={}), headers=_BEARER, path_params=_ALBUM),
    Scenario("getArtist", 200, _pages(), headers=_BEARER, path_params=_ARTIST),
    Scenario("getArtist", 401, _pages(), headers={}, path_params=_ARTIST),
    Scenario("getArtist", 401, _pages(accepted=False), headers=_BEARER, path_params=_ARTIST),
    Scenario("getArtist", 404, _pages(found=False), headers=_BEARER, path_params=_ARTIST),
    Scenario("getArtist", 422, _pages(), headers=_BEARER, path_params={"artistId": "nope"}),
    Scenario("getArtist", 502, _pages(accepted=None), headers=_BEARER, path_params=_ARTIST),
    Scenario("getArtist", 503, lambda: create_app(env={}), headers=_BEARER, path_params=_ARTIST),
    Scenario(_STREAM, 200, _streams(), headers=_BEARER, path_params=_TRACK),
    Scenario(
        _STREAM, 206, _streams(), headers={**_BEARER, "Range": "bytes=10-"}, path_params=_TRACK
    ),
    Scenario(_STREAM, 401, _streams(), headers={}, path_params=_TRACK),
    Scenario(_STREAM, 401, _streams(accepted=False), headers=_BEARER, path_params=_TRACK),
    Scenario(_STREAM, 404, _streams(TrackUnavailable()), headers=_BEARER, path_params=_TRACK),
    Scenario(
        _STREAM, 416, _streams(), headers={**_BEARER, "Range": "bytes=5000-"}, path_params=_TRACK
    ),
    Scenario(_STREAM, 422, _streams(), headers=_BEARER, path_params={"videoId": "short"}),
    Scenario(_STREAM, 503, _streams(YouTubeBlockedError(900)), headers=_BEARER, path_params=_TRACK),
    Scenario(_STREAM, 502, _streams(None), headers=_BEARER, path_params=_TRACK),
    Scenario(_STREAM, 502, _streams(available=False), headers=_BEARER, path_params=_TRACK),
    Scenario(_STREAM, 502, _streams(accepted=None), headers=_BEARER, path_params=_TRACK),
    Scenario(
        _STREAM,
        503,
        lambda: create_app(stream_resolver=FakeStreamResolver(), env={}),
        headers=_BEARER,
        path_params=_TRACK,
    ),
    Scenario(_PREPARE, 200, _streams(), headers=_BEARER, path_params=_TRACK),
    Scenario(_PREPARE, 401, _streams(), headers={}, path_params=_TRACK),
    Scenario(_PREPARE, 401, _streams(accepted=False), headers=_BEARER, path_params=_TRACK),
    Scenario(_PREPARE, 404, _streams(TrackUnavailable()), headers=_BEARER, path_params=_TRACK),
    Scenario(_PREPARE, 422, _streams(), headers=_BEARER, path_params={"videoId": "short"}),
    Scenario(
        _PREPARE, 503, _streams(YouTubeBlockedError(900)), headers=_BEARER, path_params=_TRACK
    ),
    Scenario(_PREPARE, 502, _streams(None), headers=_BEARER, path_params=_TRACK),
    Scenario(_PREPARE, 502, _streams(accepted=None), headers=_BEARER, path_params=_TRACK),
    Scenario(
        _PREPARE,
        503,
        lambda: create_app(stream_resolver=FakeStreamResolver(), env={}),
        headers=_BEARER,
        path_params=_TRACK,
    ),
]


def _call(scenario: Scenario) -> Any:  # noqa: ANN401 — réponse httpx
    method, template, _ = operation(scenario.operation_id)
    path = template.format_map(scenario.path_params or {})
    client = TestClient(scenario.app(), raise_server_exceptions=False)
    if isinstance(scenario.body, str | bytes):
        return client.request(
            method, path, content=scenario.body, headers=scenario.headers, params=scenario.params
        )
    return client.request(
        method, path, json=scenario.body, headers=scenario.headers, params=scenario.params
    )


@pytest.mark.parametrize(
    "scenario", SCENARIOS, ids=[f"{s.operation_id}-{s.status}" for s in SCENARIOS]
)
def test_should_answer_as_the_contract_says(scenario: Scenario) -> None:
    response = _call(scenario)

    assert response.status_code == scenario.status
    assert_conforms(response, scenario.operation_id)


def test_should_exercise_every_documented_response() -> None:
    documented = {
        (op["operationId"], status)
        for _, _, op in operations()
        for status in op["responses"]
        if status != "default"
    }
    exercised = {(s.operation_id, str(s.status)) for s in SCENARIOS}

    assert documented <= exercised
    assert any(s.status == 500 for s in SCENARIOS), "réponse `default` non provoquée"


def test_should_serve_exactly_the_routes_of_the_contract() -> None:
    # Les routeurs inclus ne sont plus aplatis dans `app.routes` : on suit leurs contextes.
    served = {
        (method.lower(), context.path)
        for context in iter_route_contexts(create_app(env={}).routes)
        if isinstance(context.route, APIRoute)
        for method in context.methods or ()
    }

    assert served == {(method, path) for method, path, _ in operations()}


@pytest.mark.parametrize(("method", "path"), [("get", "/v1/unknown"), ("delete", "/v1/health")])
def test_should_describe_routing_errors_as_problems(method: str, path: str) -> None:
    response = TestClient(create_app(env={})).request(method, path)

    assert response.headers["content-type"] == "application/problem+json"
    assert response.json()["code"] in {"not_found", "method_not_allowed"}


def test_should_not_publish_a_generated_schema() -> None:
    client = TestClient(create_app(env={}))

    assert client.get("/openapi.json").status_code == 404
    assert client.get("/docs").status_code == 404
