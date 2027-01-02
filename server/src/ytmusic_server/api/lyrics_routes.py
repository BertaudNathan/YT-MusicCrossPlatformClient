"""Route `GET /v1/tracks/{videoId}/lyrics` : paroles d'un titre (US-LYRICS-01), demandées sans
compte à YouTube Music (ADR 0010)."""

from typing import Annotated

from fastapi import APIRouter, Depends, Header, Path, Request

from ytmusic_server.api.bearer import access_token
from ytmusic_server.api.catalog_bodies import CamelModel
from ytmusic_server.api.page_routes import found, use_case_of
from ytmusic_server.api.radio_routes import VIDEO_ID
from ytmusic_server.api.search_routes import language_of
from ytmusic_server.application.read_lyrics import ReadLyrics

router = APIRouter(prefix="/v1", tags=["catalog"])


class LyricsLineBody(CamelModel):
    text: str
    start_milliseconds: int | None


class LyricsBody(CamelModel):
    lines: list[LyricsLineBody]
    source: str | None


def get_read_lyrics(request: Request) -> ReadLyrics:
    return use_case_of(request, "read_lyrics", ReadLyrics)


@router.get("/tracks/{videoId}/lyrics", response_model_by_alias=True)
def get_track_lyrics(
    token: Annotated[str, Depends(access_token)],
    video_id: Annotated[str, Path(alias="videoId", pattern=VIDEO_ID)],
    use_case: Annotated[ReadLyrics, Depends(get_read_lyrics)],
    accept_language: Annotated[str, Header(max_length=256)] = "",
) -> LyricsBody:
    """Bloquant (ytmusicapi) : FastAPI l'exécute hors de la boucle d'évènements."""
    lyrics = found(use_case(token, video_id, language_of(accept_language)))
    return LyricsBody(
        lines=[
            LyricsLineBody(text=line.text, start_milliseconds=line.start_milliseconds)
            for line in lyrics.lines
        ],
        source=lyrics.source,
    )
