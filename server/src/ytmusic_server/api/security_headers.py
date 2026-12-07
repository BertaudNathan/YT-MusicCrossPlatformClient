"""En-têtes de sécurité ajoutés à toutes les réponses (OWASP Secure Headers)."""

from collections.abc import Awaitable, Callable
from typing import Final

from fastapi import Request, Response

SECURITY_HEADERS: Final = {
    "X-Content-Type-Options": "nosniff",
    "X-Frame-Options": "DENY",
    "Referrer-Policy": "no-referrer",
    "Cache-Control": "no-store",
}


async def add_security_headers(
    request: Request, call_next: Callable[[Request], Awaitable[Response]]
) -> Response:
    response = await call_next(request)
    response.headers.update(SECURITY_HEADERS)
    return response
