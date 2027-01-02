"""Point d'entrée FastAPI : assemble les dépendances (composition root)."""

import logging
import os
import time
from collections.abc import Mapping
from concurrent.futures import ThreadPoolExecutor
from typing import Final

import httpx2
from fastapi import FastAPI
from fastapi.exceptions import RequestValidationError
from starlette.exceptions import HTTPException as StarletteHTTPException

from ytmusic_server.api.access_log import log_access
from ytmusic_server.api.auth_routes import OAuthRelay, oauth_unavailable_handler
from ytmusic_server.api.auth_routes import router as auth_router
from ytmusic_server.api.library_routes import router as library_router
from ytmusic_server.api.lyrics_routes import router as lyrics_router
from ytmusic_server.api.me_routes import router as me_router
from ytmusic_server.api.page_routes import router as page_router
from ytmusic_server.api.playlist_track_routes import router as playlist_track_router
from ytmusic_server.api.playlist_write_routes import router as playlist_write_router
from ytmusic_server.api.problems import (
    ApiProblemError,
    api_problem_handler,
    http_error_handler,
    unexpected_error_handler,
    validation_error_handler,
)
from ytmusic_server.api.radio_routes import router as radio_router
from ytmusic_server.api.routes import router
from ytmusic_server.api.search_routes import router as search_router
from ytmusic_server.api.security_headers import add_security_headers
from ytmusic_server.api.stream_routes import router as stream_router
from ytmusic_server.api.stream_routes import youtube_blocked_handler, youtube_unavailable_handler
from ytmusic_server.application.arrange_playlist import (
    AddPlaylistTrack,
    MovePlaylistTrack,
    RemovePlaylistTrack,
)
from ytmusic_server.application.create_playlist import CreatePlaylist
from ytmusic_server.application.credit_tracks import CreditTracks
from ytmusic_server.application.edit_playlist import DeletePlaylist, UpdatePlaylist
from ytmusic_server.application.get_current_account import GetCurrentAccount
from ytmusic_server.application.get_library import GetLibrary
from ytmusic_server.application.get_service_info import GetServiceInfo
from ytmusic_server.application.kept_lookup import KeptLookup
from ytmusic_server.application.open_catalog_pages import OpenAlbum, OpenArtist
from ytmusic_server.application.open_playlist import OpenPlaylist
from ytmusic_server.application.rate_track import RateTrack
from ytmusic_server.application.read_lyrics import ReadLyrics
from ytmusic_server.application.relay_audio import RelayAudio
from ytmusic_server.application.search_catalog import SearchCatalog
from ytmusic_server.application.set_playlist_image import SetPlaylistImage
from ytmusic_server.application.start_radio import StartArtistRadio, StartTrackRadio
from ytmusic_server.application.stream_track import StreamTrack
from ytmusic_server.application.suggest_searches import SuggestSearches
from ytmusic_server.domain.account import AccountDirectory, TokenVerifier
from ytmusic_server.domain.audio_cache import AudioCache
from ytmusic_server.domain.catalog import Catalog
from ytmusic_server.domain.library import AccountLibrary, AccountPlaylists, AccountRatings
from ytmusic_server.domain.lyrics import LyricsArchive, LyricsSource
from ytmusic_server.domain.oauth import OAuthGateway, OAuthUnavailableError
from ytmusic_server.domain.playlist_edits import PlaylistTracks, PlaylistWriter
from ytmusic_server.domain.radio import RadioSource
from ytmusic_server.domain.service_info import VersionProvider
from ytmusic_server.domain.streams import (
    StreamFetcher,
    StreamResolver,
    YouTubeBlockedError,
    YouTubeUnavailableError,
)
from ytmusic_server.domain.track_credits import ArtistPortraitSource, TrackCreditsSource
from ytmusic_server.infrastructure.audio_cache_settings import audio_cache_from
from ytmusic_server.infrastructure.cached_stream_resolver import CachedStreamResolver
from ytmusic_server.infrastructure.file_lyrics_cache import FileLyricsCache
from ytmusic_server.infrastructure.google_oauth_gateway import (
    GoogleOAuthGateway,
    OAuthClientCredentials,
)
from ytmusic_server.infrastructure.google_token_verifier import GoogleTokenVerifier
from ytmusic_server.infrastructure.googlevideo_fetcher import GoogleVideoFetcher
from ytmusic_server.infrastructure.lrclib_archive import LrclibArchive
from ytmusic_server.infrastructure.package_version_provider import PackageVersionProvider
from ytmusic_server.infrastructure.pausing_stream_resolver import PausingStreamResolver
from ytmusic_server.infrastructure.youtube_account_directory import YouTubeAccountDirectory
from ytmusic_server.infrastructure.youtube_library import YouTubeLibrary
from ytmusic_server.infrastructure.youtube_playlist_tracks import YouTubePlaylistTracks
from ytmusic_server.infrastructure.youtube_playlist_writer import YouTubePlaylistWriter
from ytmusic_server.infrastructure.youtube_playlists import YouTubePlaylists
from ytmusic_server.infrastructure.youtube_ratings import YouTubeRatings
from ytmusic_server.infrastructure.ytdlp_stream_resolver import YtDlpStreamResolver
from ytmusic_server.infrastructure.ytmusic_catalog import YTMusicCatalog
from ytmusic_server.infrastructure.ytmusic_credits import YTMusicCredits
from ytmusic_server.infrastructure.ytmusic_lyrics import YTMusicLyrics
from ytmusic_server.infrastructure.ytmusic_portraits import YTMusicPortraits
from ytmusic_server.infrastructure.ytmusic_radios import YTMusicRadios

logger = logging.getLogger(__name__)


def create_app(  # noqa: PLR0913 — racine de composition : un port injectable par adaptateur
    version_provider: VersionProvider | None = None,
    *,
    oauth_gateway: OAuthGateway | None = None,
    account_directory: AccountDirectory | None = None,
    account_library: AccountLibrary | None = None,
    account_playlists: AccountPlaylists | None = None,
    account_ratings: AccountRatings | None = None,
    playlist_writer: PlaylistWriter | None = None,
    playlist_tracks: PlaylistTracks | None = None,
    catalog: Catalog | None = None,
    radios: RadioSource | None = None,
    lyrics: LyricsSource | None = None,
    lyrics_archive: LyricsArchive | None = None,
    track_credits: TrackCreditsSource | None = None,
    artist_portraits: ArtistPortraitSource | None = None,
    token_verifier: TokenVerifier | None = None,
    stream_resolver: StreamResolver | None = None,
    stream_fetcher: StreamFetcher | None = None,
    env: Mapping[str, str] | None = None,
) -> FastAPI:
    """Assemble l'app. Sans `oauth_gateway`, le client OAuth est lu dans `env` (défaut :
    variables d'environnement) ; s'il manque, `/v1/auth`, `/v1/search` et `/v1/streams`
    répondent 503."""
    provider = version_provider or PackageVersionProvider()
    # Le contrat est docs/api/openapi.json (ADR 0007) : pas de second schéma généré.
    app = FastAPI(
        title="YT Music Cross-Platform API",
        version=str(provider.current_version()),
        openapi_url=None,
        docs_url=None,
        redoc_url=None,
    )
    # Client HTTP partagé vers Google, vivant toute la durée du processus.
    http = httpx2.Client()
    app.state.get_service_info = GetServiceInfo(provider)
    env = os.environ if env is None else env
    audio_cache = audio_cache_from(env)
    gateway, verifier = _google_adapters(env, http, oauth_gateway, token_verifier)
    app.state.oauth_relay = None if gateway is None else OAuthRelay.of(gateway)
    app.state.get_current_account = GetCurrentAccount(
        account_directory or YouTubeAccountDirectory(http)
    )
    credit = _crediting(track_credits or YTMusicCredits(), artist_portraits or YTMusicPortraits())
    app.state.get_library = GetLibrary(account_library or YouTubeLibrary(http), credit)
    app.state.open_playlist = OpenPlaylist(account_playlists or YouTubePlaylists(http), credit)
    app.state.rate_track = RateTrack(account_ratings or YouTubeRatings(http))
    writer = playlist_writer or YouTubePlaylistWriter(http)
    app.state.create_playlist = CreatePlaylist(writer, time.monotonic)
    app.state.update_playlist = UpdatePlaylist(writer)
    app.state.delete_playlist = DeletePlaylist(writer)
    app.state.set_playlist_image = SetPlaylistImage(writer)
    _add_track_use_cases(app, playlist_tracks or YouTubePlaylistTracks(http))
    _add_catalog_use_cases(app, verifier, catalog, radios)
    app.state.read_lyrics = (
        None
        if verifier is None
        else ReadLyrics(
            verifier,
            lyrics or YTMusicLyrics(),
            lyrics_archive or LrclibArchive(http),
            # Gardées avec l'audio, par le même choix de l'hébergeur (ADR 0040).
            None if audio_cache is None else FileLyricsCache(audio_cache.folder),
        )
    )
    app.state.stream_track = _stream_track(verifier, stream_resolver, audio_cache)
    app.state.relay_audio = RelayAudio(stream_fetcher or GoogleVideoFetcher(http), audio_cache)
    app.middleware("http")(add_security_headers)
    # Ajouté en dernier : le plus externe, il journalise aussi les réponses des autres.
    app.middleware("http")(log_access)
    _add_problem_handlers(app)
    for routes in (
        router,
        auth_router,
        me_router,
        library_router,
        playlist_write_router,
        playlist_track_router,
        search_router,
        page_router,
        radio_router,
        lyrics_router,
        stream_router,
    ):
        app.include_router(routes)
    return app


def _crediting(tracks: TrackCreditsSource, artists: ArtistPortraitSource) -> CreditTracks:
    """Huit requêtes à la fois à YouTube Music ; une réponse attend 5 secondes au plus pour les
    crédits, puis 5 pour les photos, bien moins que les 2 minutes de l'app pour la
    bibliothèque : la suite est gardée pour la fois suivante. Gardés une semaine : 20 000
    titres, 5 000 artistes au plus (ADR 0027)."""
    pool = ThreadPoolExecutor(max_workers=8, thread_name_prefix="credits")
    week = 7 * 86400
    return CreditTracks(
        KeptLookup(
            tracks.credits,
            time.monotonic,
            executor=pool,
            budget=5.0,
            lifetime=week,
            capacity=20_000,
        ),
        KeptLookup(
            artists.portrait,
            time.monotonic,
            executor=pool,
            budget=5.0,
            lifetime=week,
            capacity=5_000,
        ),
    )


def _add_track_use_cases(app: FastAPI, tracks: PlaylistTracks) -> None:
    app.state.add_playlist_track = AddPlaylistTrack(tracks)
    app.state.remove_playlist_track = RemovePlaylistTrack(tracks)
    app.state.move_playlist_track = MovePlaylistTrack(tracks)


_CATALOG_USE_CASES: Final = (
    "search_catalog",
    "suggest_searches",
    "open_album",
    "open_artist",
    "start_track_radio",
    "start_artist_radio",
)


def _add_catalog_use_cases(
    app: FastAPI,
    verifier: TokenVerifier | None,
    catalog: Catalog | None,
    radios: RadioSource | None,
) -> None:
    """Recherche, suggestions, pages et radios vérifient le jeton auprès de Google : sans
    vérificateur, elles restent absentes (503)."""
    if verifier is None:
        for name in _CATALOG_USE_CASES:
            setattr(app.state, name, None)
        return
    catalog = catalog or YTMusicCatalog()
    app.state.search_catalog = SearchCatalog(verifier, catalog)
    app.state.suggest_searches = SuggestSearches(verifier, catalog)
    app.state.open_album = OpenAlbum(verifier, catalog)
    app.state.open_artist = OpenArtist(verifier, catalog)
    radios = radios or YTMusicRadios()
    app.state.start_track_radio = StartTrackRadio(verifier, radios)
    app.state.start_artist_radio = StartArtistRadio(verifier, radios)


def _stream_track(
    verifier: TokenVerifier | None, resolver: StreamResolver | None, cache: AudioCache | None
) -> StreamTrack | None:
    """La lecture aussi vérifie le jeton : absente (503) sans vérificateur."""
    if verifier is None:
        return None
    return StreamTrack(verifier, resolver or _resolver(), time.time, time.sleep, cache)


def _add_problem_handlers(app: FastAPI) -> None:
    """Toutes les erreurs deviennent des `application/problem+json` (RFC 9457)."""
    app.add_exception_handler(ApiProblemError, api_problem_handler)
    app.add_exception_handler(OAuthUnavailableError, oauth_unavailable_handler)
    app.add_exception_handler(YouTubeBlockedError, youtube_blocked_handler)
    app.add_exception_handler(YouTubeUnavailableError, youtube_unavailable_handler)
    app.add_exception_handler(RequestValidationError, validation_error_handler)
    app.add_exception_handler(StarletteHTTPException, http_error_handler)
    app.add_exception_handler(Exception, unexpected_error_handler)


def _resolver() -> StreamResolver:
    """yt-dlp, résolutions gardées une heure au plus en mémoire (ADR 0011), et en pause quand
    YouTube bloque le serveur (ADR 0041) : les titres déjà résolus restent lisibles."""
    return CachedStreamResolver(
        PausingStreamResolver(YtDlpStreamResolver(), time.time),
        time.time,
        lifetime=3600,
        margin=600,
        capacity=256,
    )


def _google_adapters(
    env: Mapping[str, str],
    http: httpx2.Client,
    gateway: OAuthGateway | None,
    verifier: TokenVerifier | None,
) -> tuple[OAuthGateway | None, TokenVerifier | None]:
    """Adaptateurs Google non fournis, construits depuis le client OAuth lu dans `env`."""
    credentials = OAuthClientCredentials.from_env(env)
    if credentials is None:
        logger.warning("OAuth client not configured: /v1/auth and /v1/search answer 503")
        return gateway, verifier
    return (
        gateway or GoogleOAuthGateway(credentials, http),
        verifier or GoogleTokenVerifier(credentials.client_id, http),
    )


app = create_app()
