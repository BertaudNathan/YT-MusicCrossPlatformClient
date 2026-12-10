"""Points OAuth de Google pour le flux « appareil » (ADR 0003).

Seul ce module connaît le secret du client OAuth. Les réponses de Google sont validées
comme toute entrée externe ; les erreurs ne reprennent jamais le contenu des réponses, qui
peut contenir des jetons (exceptions levées `from None`).
"""

from collections.abc import Mapping
from dataclasses import dataclass, field
from typing import Final, Self

import httpx2
from pydantic import BaseModel, ValidationError

from ytmusic_server.domain.oauth import (
    DeviceAuthorization,
    Granted,
    OAuthUnavailableError,
    PollOutcome,
    PollStatus,
    RefreshOutcome,
    RefreshRejected,
    TokenGrant,
)

DEVICE_CODE_URL: Final = "https://oauth2.googleapis.com/device/code"
TOKEN_URL: Final = "https://oauth2.googleapis.com/token"  # noqa: S105 - URL publique, pas un secret
REVOKE_URL: Final = "https://oauth2.googleapis.com/revoke"
YOUTUBE_SCOPE: Final = "https://www.googleapis.com/auth/youtube"
DEVICE_GRANT_TYPE: Final = "urn:ietf:params:oauth:grant-type:device_code"
_TIMEOUT_SECONDS: Final = 10.0
_HTTP_OK: Final = 200
_WAITING: Final = {
    "authorization_pending": PollStatus.PENDING,
    "slow_down": PollStatus.SLOW_DOWN,
    "access_denied": PollStatus.DENIED,
    "expired_token": PollStatus.EXPIRED,
}


@dataclass(frozen=True, slots=True)
class OAuthClientCredentials:
    """Client OAuth « TV et appareils à saisie limitée » du projet."""

    client_id: str
    client_secret: str = field(repr=False)

    @classmethod
    def from_env(cls, env: Mapping[str, str]) -> Self | None:
        """Lit `YTM_OAUTH_CLIENT_ID` et `YTM_OAUTH_CLIENT_SECRET` ; `None` si incomplet."""
        client_id = env.get("YTM_OAUTH_CLIENT_ID", "").strip()
        client_secret = env.get("YTM_OAUTH_CLIENT_SECRET", "").strip()
        return cls(client_id, client_secret) if client_id and client_secret else None


class _DeviceCodeBody(BaseModel):
    device_code: str
    user_code: str
    verification_url: str
    expires_in: int
    interval: int


class _TokenBody(BaseModel):
    access_token: str
    expires_in: int
    refresh_token: str | None = None


class _ErrorBody(BaseModel):
    error: str


class GoogleOAuthGateway:
    """Implémente `OAuthGateway` avec les points OAuth de Google."""

    def __init__(self, credentials: OAuthClientCredentials, http: httpx2.Client) -> None:
        self._credentials = credentials
        self._http = http

    def request_device_code(self) -> DeviceAuthorization:
        form = {"client_id": self._credentials.client_id, "scope": YOUTUBE_SCOPE}
        status, payload = self._post(DEVICE_CODE_URL, form)
        if status != _HTTP_OK:
            raise OAuthUnavailableError(f"Device code request failed (HTTP {status})")
        body = _parse(_DeviceCodeBody, payload)
        return DeviceAuthorization(
            device_code=body.device_code,
            user_code=body.user_code,
            verification_url=body.verification_url,
            expires_in=body.expires_in,
            interval=body.interval,
        )

    def poll(self, device_code: str) -> PollOutcome:
        form = {"device_code": device_code, "grant_type": DEVICE_GRANT_TYPE}
        status, payload = self._post(TOKEN_URL, self._authenticated(form))
        if status == _HTTP_OK:
            return Granted(_grant(payload))
        error = _error_code(payload)
        if error in _WAITING:
            return _WAITING[error]
        raise OAuthUnavailableError(f"Token request failed (HTTP {status}, {error})")

    def refresh(self, refresh_token: str) -> RefreshOutcome:
        form = {"refresh_token": refresh_token, "grant_type": "refresh_token"}
        status, payload = self._post(TOKEN_URL, self._authenticated(form))
        if status == _HTTP_OK:
            return _grant(payload)
        error = _error_code(payload)
        if error == "invalid_grant":
            return RefreshRejected()
        raise OAuthUnavailableError(f"Refresh request failed (HTTP {status}, {error})")

    def revoke(self, token: str) -> None:
        # Le point de révocation n'exige pas le secret du client ; Google répond 200 sans
        # corps JSON garanti, d'où un appel sans `_post`.
        try:
            response = self._http.post(REVOKE_URL, data={"token": token}, timeout=_TIMEOUT_SECONDS)
        except httpx2.HTTPError as error:
            message = f"Google OAuth unreachable ({type(error).__name__})"
            raise OAuthUnavailableError(message) from None
        if response.status_code == _HTTP_OK:
            return
        error_code = _error_code(_json_or_none(response))
        if error_code != "invalid_token":
            message = f"Revoke request failed (HTTP {response.status_code}, {error_code})"
            raise OAuthUnavailableError(message)

    def _authenticated(self, form: dict[str, str]) -> dict[str, str]:
        credentials = {
            "client_id": self._credentials.client_id,
            "client_secret": self._credentials.client_secret,
        }
        return credentials | form

    def _post(self, url: str, form: dict[str, str]) -> tuple[int, object]:
        try:
            response = self._http.post(url, data=form, timeout=_TIMEOUT_SECONDS)
        except httpx2.HTTPError as error:
            message = f"Google OAuth unreachable ({type(error).__name__})"
            raise OAuthUnavailableError(message) from None
        try:
            payload: object = response.json()
        except ValueError:
            raise OAuthUnavailableError("Google OAuth answered with invalid JSON") from None
        return response.status_code, payload


def _parse[M: BaseModel](model: type[M], payload: object) -> M:
    try:
        return model.model_validate(payload)
    except ValidationError:
        # Le détail de validation recopie les valeurs reçues, dont les jetons : on le tait.
        raise OAuthUnavailableError(f"Unexpected Google OAuth answer ({model.__name__})") from None


def _grant(payload: object) -> TokenGrant:
    body = _parse(_TokenBody, payload)
    return TokenGrant(body.access_token, body.expires_in, body.refresh_token)


def _json_or_none(response: httpx2.Response) -> object:
    try:
        payload: object = response.json()
    except ValueError:
        return None
    return payload


def _error_code(payload: object) -> str | None:
    try:
        return _ErrorBody.model_validate(payload).error
    except ValidationError:
        return None
