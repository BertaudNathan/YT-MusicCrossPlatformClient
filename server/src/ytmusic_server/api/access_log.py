"""Journal d'accès conforme au RGPD (docs/conventions/rgpd.md), à la place de celui d'uvicorn.

Chaque requête produit un enregistrement : IP tronquée, méthode, route sans query string,
code de réponse (l'horodatage est ajouté par le formateur). Jamais d'en-tête, de jeton,
de paramètre de requête ni d'identifiant de compte.
"""

import ipaddress
import logging
from collections.abc import Awaitable, Callable
from typing import Final

from fastapi import Request, Response
from starlette.routing import BaseRoute

ACCESS_LOGGER_NAME: Final = "ytmusic_server.access"
_UNKNOWN: Final = "-"
_IPV4_PREFIX: Final = 24
_IPV6_PREFIX: Final = 48
_SERVER_ERROR: Final = 500

_logger = logging.getLogger(ACCESS_LOGGER_NAME)


def truncate_ip(host: str | None) -> str:
    """Ramène l'adresse à son réseau (/24 en IPv4, /48 en IPv6) ; `-` si illisible."""
    try:
        address = ipaddress.ip_address(host or "")
    except ValueError:
        return _UNKNOWN
    if isinstance(address, ipaddress.IPv6Address) and address.ipv4_mapped is not None:
        address = address.ipv4_mapped
    prefix = _IPV4_PREFIX if isinstance(address, ipaddress.IPv4Address) else _IPV6_PREFIX
    return str(ipaddress.ip_network(f"{address}/{prefix}", strict=False).network_address)


async def log_access(
    request: Request, call_next: Callable[[Request], Awaitable[Response]]
) -> Response:
    status = _SERVER_ERROR
    try:
        response = await call_next(request)
        status = response.status_code
        return response
    finally:
        _record(request, status)


def _record(request: Request, status: int) -> None:
    fields = {
        "client_ip": truncate_ip(request.client.host if request.client else None),
        "method": request.method,
        "path": _route_path(request),
        "status": status,
    }
    _logger.info("%(client_ip)s %(method)s %(path)s %(status)s", fields, extra=fields)


def _route_path(request: Request) -> str:
    # Le gabarit (`/v1/items/{item_id}`) évite d'écrire un identifiant passé dans le chemin.
    route = request.scope.get("route")
    if isinstance(route, BaseRoute) and hasattr(route, "path"):
        return str(route.path)
    return request.url.path
