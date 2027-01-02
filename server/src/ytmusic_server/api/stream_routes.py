"""Routes `/v1/streams/{videoId}` : audio d'un titre, relayé depuis YouTube (ADR 0011) ou
gardé par un serveur privé (ADR 0033)."""

import logging
import math
from typing import Annotated, Final

from fastapi import APIRouter, Depends, Header, Path, Query, Request
from fastapi.responses import JSONResponse, Response, StreamingResponse

from ytmusic_server.api.bearer import access_token
from ytmusic_server.api.problems import ApiProblemError, ProblemCode, problem_response
from ytmusic_server.application.relay_audio import RelayAudio
from ytmusic_server.application.stream_track import StreamTrack
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.streams import (
    AudioContainer,
    AudioFormat,
    AudioQuality,
    RangeUnsatisfiable,
    StreamOutcome,
    StreamPlan,
    TrackUnavailable,
    VideoId,
    YouTubeBlockedError,
)

router = APIRouter(prefix="/v1", tags=["playback"])
logger = logging.getLogger(__name__)

_VIDEO_ID_PATTERN: Final = r"^[A-Za-z0-9_-]{11}$"
_RANGE_PATTERN: Final = r"^bytes=[0-9]*-[0-9]*$"


def get_stream_track(request: Request) -> StreamTrack:
    """Sans client OAuth configuré, aucun jeton ne peut être vérifié : 503."""
    use_case: StreamTrack | None = request.app.state.stream_track
    if use_case is None:
        raise ApiProblemError(ProblemCode.OAUTH_NOT_CONFIGURED)
    return use_case


def get_relay_audio(request: Request) -> RelayAudio:
    use_case: RelayAudio = request.app.state.relay_audio
    return use_case


@router.get("/streams/{videoId}", response_class=StreamingResponse)
def stream_audio(  # noqa: PLR0913 — un paramètre par élément de la requête et par dépendance
    *,
    token: Annotated[str, Depends(access_token)],
    video_id: Annotated[str, Path(alias="videoId", pattern=_VIDEO_ID_PATTERN)],
    use_case: Annotated[StreamTrack, Depends(get_stream_track)],
    relay: Annotated[RelayAudio, Depends(get_relay_audio)],
    container: Annotated[AudioContainer, Query()] = AudioContainer.WEBM,
    quality: Annotated[AudioQuality, Query()] = AudioQuality.HIGH,
    range_header: Annotated[
        str | None, Header(alias="Range", max_length=64, pattern=_RANGE_PATTERN)
    ] = None,
) -> StreamingResponse:
    """Bloquant (yt-dlp, attente de YouTube) : FastAPI l'exécute hors de la boucle."""
    video = VideoId.of(video_id)
    assert video is not None  # noqa: S101 — garanti par le motif du chemin
    audio_format = AudioFormat(container, quality)
    plan = _plan_of(use_case(token, video, audio_format, range_header))
    stream, byte_range = plan.stream, plan.byte_range
    headers = {"Accept-Ranges": "bytes", "Content-Length": str(byte_range.length)}
    if plan.partial:
        headers["Content-Range"] = f"bytes {byte_range.start}-{byte_range.end}/{stream.size}"
    return StreamingResponse(
        relay(video, audio_format, plan),
        status_code=206 if plan.partial else 200,
        media_type=stream.mime_type,
        headers=headers,
    )


@router.head("/streams/{videoId}")
def prepare_audio(
    *,
    token: Annotated[str, Depends(access_token)],
    video_id: Annotated[str, Path(alias="videoId", pattern=_VIDEO_ID_PATTERN)],
    use_case: Annotated[StreamTrack, Depends(get_stream_track)],
    container: Annotated[AudioContainer, Query()] = AudioContainer.WEBM,
    quality: Annotated[AudioQuality, Query()] = AudioQuality.HIGH,
) -> Response:
    """Résout le titre et attend que YouTube le serve, sans rien relayer : le `GET` qui suit
    trouve la résolution en cache et répond aussitôt, avant que le lecteur n'abandonne."""
    video = VideoId.of(video_id)
    assert video is not None  # noqa: S101 — garanti par le motif du chemin
    stream = _plan_of(use_case(token, video, AudioFormat(container, quality), None)).stream
    return Response(
        media_type=stream.mime_type,
        headers={"Accept-Ranges": "bytes", "Content-Length": str(stream.size)},
    )


def _plan_of(outcome: StreamOutcome) -> StreamPlan:
    match outcome:
        case TokenRejected():
            raise ApiProblemError(ProblemCode.TOKEN_REJECTED)
        case TrackUnavailable():
            raise ApiProblemError(ProblemCode.TRACK_UNAVAILABLE)
        case RangeUnsatisfiable(size=size):
            raise ApiProblemError(
                ProblemCode.RANGE_NOT_SATISFIABLE, {"Content-Range": f"bytes */{size}"}
            )
        case StreamPlan():
            return outcome


async def youtube_unavailable_handler(request: Request, error: Exception) -> JSONResponse:
    """Panne de YouTube : 502 sans détail ; le message journalisé ne contient aucune URL."""
    logger.warning("YouTube unavailable: %s", error)
    return problem_response(ProblemCode.YOUTUBE_UNAVAILABLE)


async def youtube_blocked_handler(request: Request, error: Exception) -> JSONResponse:
    """YouTube refuse ce serveur : 503, et quand redemander. Déjà journalisé une fois pour toute
    la pause ; l'en-tête suffit à l'app, une réponse à `HEAD` n'ayant pas de corps."""
    assert isinstance(error, YouTubeBlockedError)  # noqa: S101 — enregistré pour ce seul type
    seconds = max(1, math.ceil(error.retry_after))
    return problem_response(ProblemCode.YOUTUBE_BLOCKED, headers={"Retry-After": str(seconds)})
