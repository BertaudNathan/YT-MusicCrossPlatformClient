"""Erreurs au format RFC 9457 (`application/problem+json`), décrites dans le contrat et
dans docs/api/erreurs.md (ADR 0007). Aucune donnée reçue n'est recopiée dans une erreur."""

import logging
from collections.abc import Mapping, Sequence
from enum import StrEnum
from typing import Final

from fastapi import Request, status
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException

from ytmusic_server.api.security_headers import SECURITY_HEADERS

logger = logging.getLogger(__name__)

MEDIA_TYPE: Final = "application/problem+json"
TYPE_BASE: Final = (
    "https://github.com/BertaudNathan/YT-MusicCrossPlatformClient/blob/develop/docs/api/erreurs.md#"
)


class ProblemCode(StrEnum):
    INVALID_REQUEST = "invalid_request"
    MISSING_TOKEN = "missing_token"  # noqa: S105 — nom d'erreur, pas un secret
    TOKEN_REJECTED = "token_rejected"  # noqa: S105
    REFRESH_REJECTED = "refresh_rejected"
    NO_CHANNEL = "no_channel"
    NOT_FOUND = "not_found"
    TRACK_UNAVAILABLE = "track_unavailable"
    RANGE_NOT_SATISFIABLE = "range_not_satisfiable"
    METHOD_NOT_ALLOWED = "method_not_allowed"
    OAUTH_UNAVAILABLE = "oauth_unavailable"
    YOUTUBE_UNAVAILABLE = "youtube_unavailable"
    YOUTUBE_BLOCKED = "youtube_blocked"
    OAUTH_NOT_CONFIGURED = "oauth_not_configured"
    PLAYLIST_REFUSED = "playlist_refused"
    IMAGE_REFUSED = "image_refused"
    INTERNAL_ERROR = "internal_error"


# Statut et titre, identiques pour toutes les occurrences d'un même code.
_PROBLEMS: Final[Mapping[ProblemCode, tuple[int, str]]] = {
    ProblemCode.INVALID_REQUEST: (422, "Invalid request"),
    ProblemCode.MISSING_TOKEN: (401, "Missing access token"),
    ProblemCode.TOKEN_REJECTED: (401, "Access token rejected"),
    ProblemCode.REFRESH_REJECTED: (401, "Refresh token rejected"),
    ProblemCode.NO_CHANNEL: (409, "No YouTube channel"),
    ProblemCode.NOT_FOUND: (404, "Not found"),
    ProblemCode.TRACK_UNAVAILABLE: (404, "Track unavailable"),
    ProblemCode.RANGE_NOT_SATISFIABLE: (416, "Range not satisfiable"),
    ProblemCode.METHOD_NOT_ALLOWED: (405, "Method not allowed"),
    ProblemCode.OAUTH_UNAVAILABLE: (502, "Google unavailable"),
    ProblemCode.YOUTUBE_UNAVAILABLE: (502, "YouTube unavailable"),
    ProblemCode.YOUTUBE_BLOCKED: (503, "YouTube blocks the server"),
    ProblemCode.OAUTH_NOT_CONFIGURED: (503, "Sign-in not configured"),
    ProblemCode.PLAYLIST_REFUSED: (409, "Playlist refused"),
    ProblemCode.IMAGE_REFUSED: (409, "Image refused"),
    ProblemCode.INTERNAL_ERROR: (500, "Internal error"),
}

# RFC 6750 : un 401 dit quel schéma d'authentification est attendu.
_CHALLENGES: Final[Mapping[ProblemCode, str]] = {
    ProblemCode.MISSING_TOKEN: "Bearer",
    ProblemCode.TOKEN_REJECTED: 'Bearer error="invalid_token"',
    ProblemCode.REFRESH_REJECTED: 'Bearer error="invalid_token"',
}


class ApiProblemError(Exception):
    """Erreur métier levée par une route, rendue en `application/problem+json`."""

    def __init__(self, code: ProblemCode, headers: Mapping[str, str] | None = None) -> None:
        super().__init__(code.value)
        self.code = code
        self.headers = dict(headers or {})


def problem_response(
    code: ProblemCode,
    *,
    detail: str | None = None,
    errors: Sequence[object] = (),
    headers: Mapping[str, str] | None = None,
) -> JSONResponse:
    status_code, title = _PROBLEMS[code]
    body: dict[str, object] = {
        "type": TYPE_BASE + code.value,
        "title": title,
        "status": status_code,
        "code": code.value,
    }
    if detail is not None:
        body["detail"] = detail
    if errors:
        body["errors"] = list(errors)
    # Posés ici aussi : une erreur 500 ne traverse pas les middlewares de l'app.
    all_headers = {**SECURITY_HEADERS, **(headers or {})}
    if code in _CHALLENGES:
        all_headers["WWW-Authenticate"] = _CHALLENGES[code]
    return JSONResponse(body, status_code=status_code, headers=all_headers, media_type=MEDIA_TYPE)


async def api_problem_handler(request: Request, error: Exception) -> JSONResponse:
    assert isinstance(error, ApiProblemError)  # noqa: S101 — enregistré pour ce seul type
    return problem_response(error.code, headers=error.headers)


async def http_error_handler(request: Request, error: Exception) -> JSONResponse:
    """Erreurs du routage (route ou méthode inconnue)."""
    assert isinstance(error, StarletteHTTPException)  # noqa: S101
    if error.status_code == status.HTTP_405_METHOD_NOT_ALLOWED:
        return problem_response(ProblemCode.METHOD_NOT_ALLOWED)
    if error.status_code == status.HTTP_404_NOT_FOUND:
        return problem_response(ProblemCode.NOT_FOUND)
    logger.error("Unmapped HTTP error %s", error.status_code)
    return problem_response(ProblemCode.INTERNAL_ERROR)


async def validation_error_handler(request: Request, error: Exception) -> JSONResponse:
    """422 : champs ou paramètres refusés, nommés sans les valeurs reçues."""
    assert isinstance(error, RequestValidationError)  # noqa: S101
    errors = [
        _field_error(item.get("loc", ()), str(item.get("msg", "Invalid")))
        for item in error.errors()
    ]
    return problem_response(
        ProblemCode.INVALID_REQUEST,
        detail="The request does not match the contract.",
        errors=errors or [{"pointer": "#", "detail": "Invalid request"}],
    )


async def unexpected_error_handler(request: Request, error: Exception) -> JSONResponse:
    """Bogue : 500 sans détail ; seul le type d'exception est journalisé."""
    logger.error("Unexpected error: %s", type(error).__name__)
    return problem_response(ProblemCode.INTERNAL_ERROR)


_PARAMETER_PLACES: Final = ("query", "header", "path", "cookie")


def _field_error(location: Sequence[object], detail: str) -> dict[str, str]:
    """Paramètre désigné par son nom ; champ du corps par un pointeur JSON."""
    if len(location) > 1 and location[0] in _PARAMETER_PLACES:
        return {"parameter": str(location[1]), "detail": detail}
    return {"pointer": _pointer(location), "detail": detail}


def _pointer(location: Sequence[object]) -> str:
    """`("body", "deviceCode")` → `#/deviceCode` (RFC 6901)."""
    parts = [str(part) for part in location[1:]] if location[:1] == ("body",) else []
    escaped = (part.replace("~", "~0").replace("/", "~1") for part in parts)
    return "/".join(["#", *escaped])
