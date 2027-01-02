"""Doubles partagés par les tests de l'API et du contrat."""

from collections.abc import Iterator, Mapping

from ytmusic_server.domain.account import AccountLookup, TokenAccepted, TokenCheck, TokenRejected
from ytmusic_server.domain.catalog import (
    AlbumPage,
    ArtistPage,
    Artwork,
    CatalogItemNotFound,
    SearchFilter,
    SearchQuery,
    SearchResults,
    SearchSuggestions,
)
from ytmusic_server.domain.library import LibraryOutcome, PlaylistOutcome, RatingOutcome
from ytmusic_server.domain.lyrics import Lyrics, LyricsLookup, Song
from ytmusic_server.domain.oauth import (
    DeviceAuthorization,
    OAuthUnavailableError,
    PollOutcome,
    PollStatus,
    RefreshOutcome,
    TokenGrant,
)
from ytmusic_server.domain.playlist_edits import (
    CreationOutcome,
    EditOutcome,
    ImageOutcome,
    PlaylistDraft,
    PlaylistImage,
)
from ytmusic_server.domain.radio import RadioLookup
from ytmusic_server.domain.semantic_version import SemanticVersion
from ytmusic_server.domain.streams import (
    AudioFormat,
    AudioStream,
    ByteRange,
    Resolution,
    VideoId,
    YouTubeUnavailableError,
)
from ytmusic_server.domain.track_credits import TrackCredits

AUTHORIZATION = DeviceAuthorization(
    device_code="AH-device",
    user_code="ABCD-EFGH",
    verification_url="https://www.google.com/device",
    expires_in=1800,
    interval=5,
)
GRANT = TokenGrant(access_token="ya29.access", expires_in=3599, refresh_token="1//refresh")


class FakeGateway:
    def __init__(
        self,
        poll: PollOutcome = PollStatus.PENDING,
        refresh: RefreshOutcome = GRANT,
        *,
        unavailable: bool = False,
    ) -> None:
        self._poll = poll
        self._refresh = refresh
        self._unavailable = unavailable
        self.revoked: list[str] = []

    def request_device_code(self) -> DeviceAuthorization:
        self._fail_if_unavailable()
        return AUTHORIZATION

    def poll(self, device_code: str) -> PollOutcome:
        self._fail_if_unavailable()
        return self._poll

    def refresh(self, refresh_token: str) -> RefreshOutcome:
        self._fail_if_unavailable()
        return self._refresh

    def revoke(self, token: str) -> None:
        self._fail_if_unavailable()
        self.revoked.append(token)

    def _fail_if_unavailable(self) -> None:
        if self._unavailable:
            raise OAuthUnavailableError("Google OAuth unreachable")


class FakeDirectory:
    def __init__(self, outcome: AccountLookup | None) -> None:
        self._outcome = outcome
        self.tokens: list[str] = []

    def current(self, access_token: str) -> AccountLookup:
        self.tokens.append(access_token)
        if self._outcome is None:
            raise OAuthUnavailableError("YouTube unreachable")
        return self._outcome


class FakeVersionProvider:
    def current_version(self) -> SemanticVersion:
        return SemanticVersion.parse("0.9.1")


class FakeCatalog:
    """Catalogue factice : renvoie ce qui lui est donné, ou lève pour ce qui vaut None."""

    def __init__(
        self,
        outcome: SearchResults | None = None,
        *,
        suggestions: SearchSuggestions | None = None,
        album: AlbumPage | CatalogItemNotFound | None = None,
        artist: ArtistPage | CatalogItemNotFound | None = None,
    ) -> None:
        self._outcome = outcome
        self._suggestions = suggestions
        self._album = album
        self._artist = artist
        self.opened: list[tuple[str, str, str]] = []
        self.searches: list[tuple[str, SearchFilter, str]] = []
        self.suggested: list[tuple[str, str]] = []

    def search(
        self, query: SearchQuery, search_filter: SearchFilter, language: str
    ) -> SearchResults:
        self.searches.append((query.text, search_filter, language))
        if self._outcome is None:
            raise OAuthUnavailableError("YouTube Music unreachable")
        return self._outcome

    def suggest(self, query: SearchQuery, language: str) -> SearchSuggestions:
        self.suggested.append((query.text, language))
        if self._suggestions is None:
            raise OAuthUnavailableError("YouTube Music unreachable")
        return self._suggestions

    def album(self, album_id: str, language: str) -> AlbumPage | CatalogItemNotFound:
        self.opened.append(("album", album_id, language))
        if self._album is None:
            raise OAuthUnavailableError("YouTube Music unreachable")
        return self._album

    def artist(self, artist_id: str, language: str) -> ArtistPage | CatalogItemNotFound:
        self.opened.append(("artist", artist_id, language))
        if self._artist is None:
            raise OAuthUnavailableError("YouTube Music unreachable")
        return self._artist


class FakeRadios:
    """Radios factices : la même pour tous, ou YouTube Music injoignable (None)."""

    def __init__(self, outcome: RadioLookup | None) -> None:
        self._outcome = outcome
        self.started: list[tuple[str, str, str]] = []

    def of_track(self, video_id: str, language: str) -> RadioLookup:
        return self._start("track", video_id, language)

    def of_artist(self, artist_id: str, language: str) -> RadioLookup:
        return self._start("artist", artist_id, language)

    def _start(self, kind: str, seed: str, language: str) -> RadioLookup:
        self.started.append((kind, seed, language))
        if self._outcome is None:
            raise OAuthUnavailableError("YouTube Music unreachable")
        return self._outcome


class FakeLyrics:
    """Paroles factices : les mêmes pour tous, ou YouTube Music injoignable (None)."""

    def __init__(self, outcome: LyricsLookup | None) -> None:
        self._outcome = outcome
        self.asked: list[tuple[str, str]] = []

    def of_track(self, video_id: str, language: str) -> LyricsLookup:
        self.asked.append((video_id, language))
        if self._outcome is None:
            raise OAuthUnavailableError("YouTube Music unreachable")
        return self._outcome


class FakeLyricsArchive:
    """Archive factice : les mêmes paroles pour toutes les chansons, ou aucune."""

    def __init__(self, lyrics: Lyrics | None = None) -> None:
        self._lyrics = lyrics
        self.asked: list[tuple[Song, str]] = []

    def find(self, song: Song, language: str) -> Lyrics | None:
        self.asked.append((song, language))
        return self._lyrics


class FakeVerifier:
    """Vérificateur de jeton factice : accepte, refuse, ou lève si `accepted` vaut None."""

    def __init__(self, *, accepted: bool | None = True) -> None:
        self._accepted = accepted
        self.tokens: list[str] = []

    def verify(self, access_token: str) -> TokenCheck:
        self.tokens.append(access_token)
        if self._accepted is None:
            raise OAuthUnavailableError("Google unreachable")
        return TokenAccepted() if self._accepted else TokenRejected()


AUDIO = AudioStream(
    url="https://rr1---sn-a.googlevideo.com/videoplayback?expire=1",
    headers={"User-Agent": "Mozilla/5.0"},
    size=1000,
    mime_type="audio/webm",
    available_at=0.0,
    expires_at=3600.0,
)


class FakeStreamResolver:
    """Résolveur factice : renvoie `outcome`, ou lève s'il vaut None ou est une erreur."""

    def __init__(self, outcome: Resolution | Exception | None = AUDIO) -> None:
        self._outcome = outcome
        self.asked: list[tuple[str, AudioFormat]] = []

    def resolve(self, video_id: VideoId, audio_format: AudioFormat) -> Resolution:
        self.asked.append((video_id.value, audio_format))
        if self._outcome is None:
            raise YouTubeUnavailableError("YouTube unreachable")
        if isinstance(self._outcome, Exception):
            raise self._outcome
        return self._outcome


class FakeStreamFetcher:
    """Relais factice : des octets `x` à la taille de la plage, ou lève si `available` est faux."""

    def __init__(self, *, available: bool = True) -> None:
        self._available = available
        self.opened: list[ByteRange] = []

    def open(self, stream: AudioStream, byte_range: ByteRange) -> Iterator[bytes]:
        self.opened.append(byte_range)
        if not self._available:
            raise YouTubeUnavailableError("googlevideo refused the stream")
        return iter([b"x" * byte_range.length])


class FakeLibrary:
    """Bibliothèque factice : renvoie `outcome`, ou lève si `outcome` vaut None."""

    def __init__(self, outcome: LibraryOutcome | None) -> None:
        self._outcome = outcome
        self.tokens: list[str] = []

    def library(self, access_token: str) -> LibraryOutcome:
        self.tokens.append(access_token)
        if self._outcome is None:
            raise OAuthUnavailableError("YouTube unreachable")
        return self._outcome


class FakePlaylists:
    """Playlists factices : renvoie `outcome`, ou lève si `outcome` vaut None."""

    def __init__(self, outcome: PlaylistOutcome | None) -> None:
        self._outcome = outcome
        self.asked: list[tuple[str, str]] = []

    def playlist(self, access_token: str, playlist_id: str) -> PlaylistOutcome:
        self.asked.append((access_token, playlist_id))
        if self._outcome is None:
            raise OAuthUnavailableError("YouTube unreachable")
        return self._outcome


class FakeRatings:
    """Notes factices : renvoie `outcome`, ou lève si `outcome` vaut None."""

    def __init__(self, outcome: RatingOutcome | None) -> None:
        self._outcome = outcome
        self.asked: list[tuple[str, str, bool]] = []

    def rate(self, access_token: str, video_id: str, *, liked: bool) -> RatingOutcome:
        self.asked.append((access_token, video_id, liked))
        if self._outcome is None:
            raise OAuthUnavailableError("YouTube unreachable")
        return self._outcome


class FakePlaylistWriter:
    """Écritures factices de playlists : renvoient `created`, `edited` (modification et
    suppression) et `image`, ou lèvent s'ils valent None, et notent les demandes."""

    def __init__(
        self,
        *,
        created: CreationOutcome | None = None,
        edited: EditOutcome | None = None,
        image: ImageOutcome | None = None,
    ) -> None:
        self._created = created
        self._edited = edited
        self._image = image
        self.updated_for: list[tuple[str, str, PlaylistDraft]] = []
        self.deleted_for: list[tuple[str, str]] = []
        self.created_for: list[tuple[str, PlaylistDraft]] = []
        self.images_for: list[tuple[str, str, PlaylistImage]] = []

    def create(self, access_token: str, draft: PlaylistDraft) -> CreationOutcome:
        self.created_for.append((access_token, draft))
        if self._created is None:
            raise OAuthUnavailableError("YouTube unreachable")
        return self._created

    def update(self, access_token: str, playlist_id: str, draft: PlaylistDraft) -> EditOutcome:
        self.updated_for.append((access_token, playlist_id, draft))
        return self._edit()

    def delete(self, access_token: str, playlist_id: str) -> EditOutcome:
        self.deleted_for.append((access_token, playlist_id))
        return self._edit()

    def _edit(self) -> EditOutcome:
        if self._edited is None:
            raise OAuthUnavailableError("YouTube unreachable")
        return self._edited

    def set_image(self, access_token: str, playlist_id: str, image: PlaylistImage) -> ImageOutcome:
        self.images_for.append((access_token, playlist_id, image))
        if self._image is None:
            raise OAuthUnavailableError("YouTube unreachable")
        return self._image


class FakePortraits:
    """Photos d'artistes factices : celles de `known`, aucune pour les autres, sans réseau."""

    def __init__(self, known: Mapping[str, Artwork | None] | None = None) -> None:
        self._known = dict(known or {})
        self.asked: list[str] = []

    def portrait(self, artist_id: str) -> Artwork | None:
        self.asked.append(artist_id)
        return self._known.get(artist_id)


class FakeCredits:
    """Crédits factices : ceux de `known`, aucun pour les autres titres, sans réseau."""

    def __init__(self, known: Mapping[str, TrackCredits] | None = None) -> None:
        self._known = dict(known or {})
        self.asked: list[str] = []

    def credits(self, video_id: str) -> TrackCredits:
        self.asked.append(video_id)
        return self._known.get(video_id, TrackCredits())


class FakeLyricsCache:
    """Paroles gardées en mémoire."""

    def __init__(self) -> None:
        self.kept: dict[tuple[str, str], Lyrics] = {}

    def find(self, video_id: str, language: str) -> Lyrics | None:
        return self.kept.get((video_id, language))

    def keep(self, video_id: str, language: str, lyrics: Lyrics) -> None:
        self.kept[video_id, language] = lyrics
