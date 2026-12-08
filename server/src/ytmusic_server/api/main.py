"""Point d'entrée FastAPI : assemble les dépendances (composition root)."""

import logging
import os
from collections.abc import Mapping

import httpx2
from fastapi import FastAPI

from ytmusic_server.api.auth_routes import OAuthRelay, oauth_unavailable_handler
from ytmusic_server.api.auth_routes import router as auth_router
from ytmusic_server.api.routes import router
from ytmusic_server.api.security_headers import add_security_headers
from ytmusic_server.application.get_service_info import GetServiceInfo
from ytmusic_server.domain.oauth import OAuthGateway, OAuthUnavailableError
from ytmusic_server.domain.service_info import VersionProvider
from ytmusic_server.infrastructure.google_oauth_gateway import (
    GoogleOAuthGateway,
    OAuthClientCredentials,
)
from ytmusic_server.infrastructure.package_version_provider import PackageVersionProvider

logger = logging.getLogger(__name__)


def create_app(
    version_provider: VersionProvider | None = None,
    *,
    oauth_gateway: OAuthGateway | None = None,
    env: Mapping[str, str] | None = None,
) -> FastAPI:
    """Assemble l'app. Sans `oauth_gateway`, le client OAuth est lu dans `env` (défaut :
    variables d'environnement) ; s'il manque, les routes `/v1/auth` répondent 503."""
    provider = version_provider or PackageVersionProvider()
    app = FastAPI(title="YT Music Cross-Platform API", version=str(provider.current_version()))
    app.state.get_service_info = GetServiceInfo(provider)
    gateway = oauth_gateway or _google_gateway(os.environ if env is None else env)
    app.state.oauth_relay = None if gateway is None else OAuthRelay.of(gateway)
    app.middleware("http")(add_security_headers)
    app.add_exception_handler(OAuthUnavailableError, oauth_unavailable_handler)
    app.include_router(router)
    app.include_router(auth_router)
    return app


def _google_gateway(env: Mapping[str, str]) -> GoogleOAuthGateway | None:
    credentials = OAuthClientCredentials.from_env(env)
    if credentials is None:
        logger.warning("OAuth client not configured: /v1/auth routes answer 503")
        return None
    # Client HTTP partagé, vivant toute la durée du processus.
    return GoogleOAuthGateway(credentials, httpx2.Client())


app = create_app()
