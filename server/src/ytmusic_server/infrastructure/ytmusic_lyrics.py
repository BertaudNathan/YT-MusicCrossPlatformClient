"""Paroles de YouTube Music par ytmusicapi (`get_lyrics`), sans compte (ADR 0010).

La file de lecture d'un titre dit où sont ses paroles. Elles viennent minutées quand YouTube
Music les a ; sinon, une seconde lecture rend la séparation des couplets, perdue dans la
première. Toute réponse est une entrée externe."""

import re
from collections.abc import Callable, Mapping
from contextlib import AbstractContextManager
from typing import Annotated, Final, Protocol

from pydantic import BaseModel, BeforeValidator, ConfigDict, Field, ValidationError
from ytmusicapi.exceptions import YTMusicServerError

from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.lyrics import Lyrics, LyricsLine, LyricsLookup, Song, TrackLyrics
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.ytmusic_catalog import open_ytmusic, unavailable_on_error
from ytmusic_server.infrastructure.ytmusic_models import Credit, Text, VideoId, or_none
from ytmusic_server.infrastructure.ytmusic_radios import seconds_of

_LYRICS_ID: Final = re.compile(r"MPLYt_[A-Za-z0-9_-]{1,64}")
_SOURCE: Final = r"[^\r\n]{1,500}"
_UPLOAD: Final = "MUSIC_VIDEO_TYPE_UGC"
_VIDEO_LABEL: Final = re.compile(
    r"\s*[(\[][^()\[\]]*\b(?:official|officiel|video|vidéo|clip|lyrics?|paroles|audio|mv)\b"
    r"[^()\[\]]*[)\]]",
    re.IGNORECASE,
)
# Réponse vide de YouTube Music : titre inconnu ou retiré.
_NO_CONTENT: Final = "No content returned by the server"


class LyricsClient(Protocol):
    def get_watch_playlist(self, *, videoId: str, limit: int) -> Mapping[str, object]: ...  # noqa: N803

    def get_lyrics(self, browseId: str, timestamps: bool) -> Mapping[str, object] | None: ...  # noqa: N803


type LyricsClientFactory = Callable[[str], AbstractContextManager[LyricsClient]]


class _Line(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    text: str
    start_time: int


class _Lyrics(BaseModel):
    lyrics: list[_Line] | str
    source: Annotated[str | None, BeforeValidator(or_none(_SOURCE))] = None

    def lines(self) -> list[LyricsLine]:
        if isinstance(self.lyrics, str):
            return [LyricsLine(text) for text in self.lyrics.splitlines()]
        return [LyricsLine(line.text, line.start_time) for line in self.lyrics]


class _Track(BaseModel):
    videoId: VideoId  # noqa: N815 — nom du champ de ytmusicapi
    title: Text
    artists: Annotated[list[Credit], Field(min_length=1)]
    length: Annotated[int, BeforeValidator(seconds_of)]
    videoType: str | None = None  # noqa: N815

    def song(self) -> Song:
        """Une vidéo mise en ligne par un utilisateur est créditée à lui : son titre nomme
        souvent l'artiste (« Artiste - Titre »)."""
        title, artist = self.title, self.artists[0].name
        if self.videoType == _UPLOAD:
            title = _VIDEO_LABEL.sub("", title).strip() or title
            before, dash, after = title.partition(" - ")
            if dash and before.strip() and after.strip():
                artist, title = before.strip(), after.strip()
        return Song(title, artist, self.length)


class YTMusicLyrics:
    """Implémente `LyricsSource`."""

    def __init__(self, open_client: LyricsClientFactory = open_ytmusic) -> None:
        self._open = open_client

    def of_track(self, video_id: str, language: str) -> LyricsLookup:
        with unavailable_on_error(), self._open(language) as client:
            watch = _watch(client, video_id)
            if watch is None:
                return CatalogItemNotFound()
            lyrics = _lyrics(client, watch.get("lyrics"))
        return TrackLyrics(lyrics, _song(watch.get("tracks"), video_id))


def _watch(client: LyricsClient, video_id: str) -> Mapping[str, object] | None:
    """File de lecture du titre ; `None` s'il est inconnu."""
    try:
        watch = client.get_watch_playlist(videoId=video_id, limit=1)
    except KeyError:
        return None
    except YTMusicServerError as error:
        if str(error).startswith(_NO_CONTENT):
            return None
        raise
    if not isinstance(watch, dict):
        raise OAuthUnavailableError("YouTube Music track not understood")
    return watch


def _lyrics(client: LyricsClient, lyrics_id: object) -> Lyrics | None:
    if not isinstance(lyrics_id, str) or not _LYRICS_ID.fullmatch(lyrics_id):
        return None
    read = _read(client, lyrics_id, timestamps=True)
    if read is None:
        return None
    lines = read.lines()
    if isinstance(read.lyrics, str):
        lines = _verses(client, lyrics_id) or lines
    return Lyrics.of(lines, read.source)


def _song(tracks: object, video_id: str) -> Song | None:
    try:
        track = _Track.model_validate(tracks[0] if isinstance(tracks, list) and tracks else None)
    except ValidationError:
        return None
    return track.song() if track.videoId == video_id else None


def _read(client: LyricsClient, lyrics_id: str, *, timestamps: bool) -> _Lyrics | None:
    try:
        raw = client.get_lyrics(lyrics_id, timestamps)
        return None if raw is None else _Lyrics.model_validate(raw)
    except (KeyError, ValidationError):
        raise OAuthUnavailableError("YouTube Music lyrics not understood") from None


def _verses(client: LyricsClient, lyrics_id: str) -> list[LyricsLine]:
    """Les lignes avec leurs couplets séparés ; aucune si cette lecture-là échoue."""
    try:
        with unavailable_on_error():
            read = _read(client, lyrics_id, timestamps=False)
    except OAuthUnavailableError:
        return []
    return [] if read is None else read.lines()
