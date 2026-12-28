"""Jeton d'accès `Authorization: Bearer`, exigé par les routes du compte et du catalogue."""

import re
from typing import Annotated, Final

from fastapi import Depends
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from ytmusic_server.api.problems import ApiProblemError, ProblemCode

_bearer = HTTPBearer(auto_error=False)
_TOKEN_PATTERN: Final = re.compile(r"^[A-Za-z0-9\-._~+/]{1,2048}=*$")


def access_token(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)],
) -> str:
    """Jeton validé avant tout appel à Google ; absent ou mal formé : 401 `missing_token`."""
    if credentials is None or not _TOKEN_PATTERN.fullmatch(credentials.credentials):
        raise ApiProblemError(ProblemCode.MISSING_TOKEN)
    return credentials.credentials
