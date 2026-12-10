"""Vérification d'un jeton d'accès par `tokeninfo` de Google (ADR 0010), sans quota YouTube.

Un jeton émis pour une autre app est refusé : le serveur ne sert que les sessions de l'app.
Le jeton est envoyé dans le corps du POST, jamais dans une URL, et n'apparaît dans aucune
erreur."""

from typing import Final

import httpx2
from pydantic import BaseModel, ValidationError

from ytmusic_server.domain.account import TokenAccepted, TokenCheck, TokenRejected
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.infrastructure.google_oauth_gateway import YOUTUBE_SCOPE

TOKENINFO_URL: Final = "https://oauth2.googleapis.com/tokeninfo"
_TIMEOUT_SECONDS: Final = 10.0
_HTTP_OK: Final = 200
_HTTP_BAD_REQUEST: Final = 400


class _TokenInfo(BaseModel):
    aud: str = ""
    scope: str = ""


class GoogleTokenVerifier:
    """Implémente `TokenVerifier`."""

    def __init__(self, client_id: str, http: httpx2.Client) -> None:
        self._client_id = client_id
        self._http = http

    def verify(self, access_token: str) -> TokenCheck:
        status, payload = self._post(access_token)
        if status == _HTTP_BAD_REQUEST:
            return TokenRejected()
        if status != _HTTP_OK:
            raise OAuthUnavailableError(f"Google tokeninfo failed (HTTP {status})")
        try:
            info = _TokenInfo.model_validate(payload)
        except ValidationError:
            raise OAuthUnavailableError("Unexpected Google tokeninfo answer") from None
        ours = info.aud == self._client_id and YOUTUBE_SCOPE in info.scope.split()
        return TokenAccepted() if ours else TokenRejected()

    def _post(self, access_token: str) -> tuple[int, object]:
        try:
            response = self._http.post(
                TOKENINFO_URL, data={"access_token": access_token}, timeout=_TIMEOUT_SECONDS
            )
            payload: object = response.json()
        except httpx2.HTTPError as error:
            raise OAuthUnavailableError(f"Google unreachable ({type(error).__name__})") from None
        except ValueError:
            raise OAuthUnavailableError("Google answered with invalid JSON") from None
        return response.status_code, payload
