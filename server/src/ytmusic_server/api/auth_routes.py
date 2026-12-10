"""Routes de connexion Google par code, relayées sans état (ADR 0003).

Les jetons transitent dans le corps des requêtes et des réponses, jamais dans l'URL ; ils
ne sont ni stockés ni journalisés. `Cache-Control: no-store` est posé par le middleware.
"""

import logging
from dataclasses import dataclass
from typing import Annotated, Literal, Self

from fastapi import APIRouter, Depends, Request, status
from fastapi.responses import JSONResponse
from pydantic import BaseModel, ConfigDict, StringConstraints
from pydantic.alias_generators import to_camel

from ytmusic_server.api.problems import ApiProblemError, ProblemCode, problem_response
from ytmusic_server.application.oauth_relay import (
    PollDeviceSignIn,
    RefreshAccessToken,
    RevokeToken,
    StartDeviceSignIn,
)
from ytmusic_server.domain.oauth import (
    Granted,
    OAuthGateway,
    PollStatus,
    RefreshRejected,
    TokenGrant,
)

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/v1/auth", tags=["auth"])

# Jeux de caractères des codes et jetons OAuth (RFC 6750, token68) : refuse le reste.
OpaqueCode = Annotated[
    str,
    StringConstraints(min_length=1, max_length=2048, pattern=r"^[A-Za-z0-9\-._~+/]+=*$"),
]


@dataclass(frozen=True, slots=True)
class OAuthRelay:
    """Cas d'usage du relais, construits sur une même passerelle."""

    start: StartDeviceSignIn
    poll: PollDeviceSignIn
    refresh: RefreshAccessToken
    revoke: RevokeToken

    @classmethod
    def of(cls, gateway: OAuthGateway) -> Self:
        return cls(
            StartDeviceSignIn(gateway),
            PollDeviceSignIn(gateway),
            RefreshAccessToken(gateway),
            RevokeToken(gateway),
        )


class _CamelModel(BaseModel):
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)


class DeviceCodeResponse(_CamelModel):
    device_code: str
    user_code: str
    verification_url: str
    expires_in: int
    interval: int


class _RequestModel(_CamelModel):
    """Corps de requête fermé : un champ inconnu est refusé (contrat, ADR 0007)."""

    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True, extra="forbid")


class TokenRequest(_RequestModel):
    device_code: OpaqueCode


class TokensResponse(_CamelModel):
    access_token: str
    expires_in: int
    refresh_token: str | None


class TokenPollResponse(_CamelModel):
    status: PollStatus | Literal["granted"]
    tokens: TokensResponse | None


class RefreshRequest(_RequestModel):
    refresh_token: OpaqueCode


class RevokeRequest(_RequestModel):
    token: OpaqueCode


def get_oauth_relay(request: Request) -> OAuthRelay:
    relay: OAuthRelay | None = request.app.state.oauth_relay
    if relay is None:
        raise ApiProblemError(ProblemCode.OAUTH_NOT_CONFIGURED)
    return relay


Relay = Annotated[OAuthRelay, Depends(get_oauth_relay)]


@router.post("/device-code", response_model_by_alias=True)
def device_code(relay: Relay) -> DeviceCodeResponse:
    authorization = relay.start()
    return DeviceCodeResponse(
        device_code=authorization.device_code,
        user_code=authorization.user_code,
        verification_url=authorization.verification_url,
        expires_in=authorization.expires_in,
        interval=authorization.interval,
    )


@router.post("/token", response_model_by_alias=True)
def token(body: TokenRequest, relay: Relay) -> TokenPollResponse:
    outcome = relay.poll(body.device_code)
    if isinstance(outcome, Granted):
        return TokenPollResponse(status="granted", tokens=_tokens(outcome.grant))
    return TokenPollResponse(status=outcome, tokens=None)


@router.post("/refresh", response_model_by_alias=True)
def refresh(body: RefreshRequest, relay: Relay) -> TokensResponse:
    outcome = relay.refresh(body.refresh_token)
    if isinstance(outcome, RefreshRejected):
        raise ApiProblemError(ProblemCode.REFRESH_REJECTED)
    return _tokens(outcome)


@router.post("/revoke", status_code=status.HTTP_204_NO_CONTENT)
def revoke(body: RevokeRequest, relay: Relay) -> None:
    """Déconnexion (US-AUTH-05) : Google retire à l'app l'accès au compte."""
    relay.revoke(body.token)


async def oauth_unavailable_handler(request: Request, error: Exception) -> JSONResponse:
    """Panne de Google : 502 sans détail ; le message journalisé ne contient aucun jeton."""
    logger.warning("Google OAuth unavailable: %s", error)
    return problem_response(ProblemCode.OAUTH_UNAVAILABLE)


def _tokens(grant: TokenGrant) -> TokensResponse:
    return TokensResponse(
        access_token=grant.access_token,
        expires_in=grant.expires_in,
        refresh_token=grant.refresh_token,
    )
