"""Route `GET /v1/me` : compte propriétaire du jeton d'accès présenté (ADR 0003)."""

import re
from typing import Annotated, Final

from fastapi import APIRouter, Depends, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel, ConfigDict
from pydantic.alias_generators import to_camel

from ytmusic_server.api.problems import ApiProblemError, ProblemCode
from ytmusic_server.application.get_current_account import GetCurrentAccount
from ytmusic_server.domain.account import NoChannel, TokenRejected

router = APIRouter(prefix="/v1", tags=["auth"])
_bearer = HTTPBearer(auto_error=False)
_TOKEN_PATTERN: Final = re.compile(r"^[A-Za-z0-9\-._~+/]{1,2048}=*$")


class MeResponse(BaseModel):
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)

    channel_id: str
    name: str


def access_token(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)],
) -> str:
    """Jeton `Authorization: Bearer`, validé avant tout appel à Google."""
    if credentials is None or not _TOKEN_PATTERN.fullmatch(credentials.credentials):
        raise ApiProblemError(ProblemCode.MISSING_TOKEN)
    return credentials.credentials


def get_current_account(request: Request) -> GetCurrentAccount:
    use_case: GetCurrentAccount = request.app.state.get_current_account
    return use_case


@router.get("/me", response_model_by_alias=True)
def me(
    token: Annotated[str, Depends(access_token)],
    use_case: Annotated[GetCurrentAccount, Depends(get_current_account)],
) -> MeResponse:
    lookup = use_case(token)
    if isinstance(lookup, TokenRejected):
        raise ApiProblemError(ProblemCode.TOKEN_REJECTED)
    if isinstance(lookup, NoChannel):
        raise ApiProblemError(ProblemCode.NO_CHANNEL)
    return MeResponse(channel_id=lookup.channel_id, name=lookup.name)
