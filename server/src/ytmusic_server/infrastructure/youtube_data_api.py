"""Requêtes à l'API YouTube Data v3 avec le jeton de l'utilisateur (ADR 0003 et 0018).

Le jeton n'apparaît jamais dans les erreurs."""

from typing import Final

import httpx2
from pydantic import BaseModel, ValidationError

from ytmusic_server.domain.oauth import OAuthUnavailableError

API_ROOT: Final = "https://www.googleapis.com/youtube/v3"
TIMEOUT_SECONDS: Final = 10.0
HTTP_OK: Final = 200
HTTP_UNAUTHORIZED: Final = 401


class _ErrorItem(BaseModel):
    reason: str


class _ErrorDetail(BaseModel):
    errors: list[_ErrorItem] = []


class _ErrorBody(BaseModel):
    error: _ErrorDetail


def get_json(
    http: httpx2.Client, resource: str, params: dict[str, str], access_token: str
) -> tuple[int, object]:
    """Statut et corps JSON de `GET {API_ROOT}/{resource}` ; lève `OAuthUnavailableError` si
    YouTube est injoignable ou répond autre chose que du JSON."""
    try:
        response = http.get(
            f"{API_ROOT}/{resource}",
            params=params,
            headers={"Authorization": f"Bearer {access_token}"},
            timeout=TIMEOUT_SECONDS,
        )
        payload: object = response.json()
    except httpx2.HTTPError as error:
        raise OAuthUnavailableError(f"YouTube unreachable ({type(error).__name__})") from None
    except ValueError:
        raise OAuthUnavailableError("YouTube answered with invalid JSON") from None
    return response.status_code, payload


def post(
    http: httpx2.Client, resource: str, params: dict[str, str], access_token: str
) -> tuple[int, object]:
    """Statut et corps JSON (`None` s'il est vide) de `POST {API_ROOT}/{resource}` ; lève
    `OAuthUnavailableError` si YouTube est injoignable."""
    try:
        response = http.post(
            f"{API_ROOT}/{resource}",
            params=params,
            headers={"Authorization": f"Bearer {access_token}"},
            timeout=TIMEOUT_SECONDS,
        )
    except httpx2.HTTPError as error:
        raise OAuthUnavailableError(f"YouTube unreachable ({type(error).__name__})") from None
    try:
        payload: object = response.json() if response.content else None
    except ValueError:
        payload = None
    return response.status_code, payload


def unexpected(resource: str, status: int, payload: object) -> OAuthUnavailableError:
    """Échec technique nommé par la raison que donne Google, si elle est lisible."""
    return OAuthUnavailableError(
        f"YouTube {resource} request failed (HTTP {status}, {reason(payload)})"
    )


def reason(payload: object) -> str | None:
    """Raison du premier échec que donne Google (`quotaExceeded`), si elle est lisible."""
    try:
        errors = _ErrorBody.model_validate(payload).error.errors
    except ValidationError:
        return None
    return errors[0].reason if errors else None
