"""Point d'entrée FastAPI : assemble les dépendances (composition root)."""

from fastapi import FastAPI

from ytmusic_server.api.routes import router
from ytmusic_server.api.security_headers import add_security_headers
from ytmusic_server.application.get_service_info import GetServiceInfo
from ytmusic_server.domain.service_info import VersionProvider
from ytmusic_server.infrastructure.package_version_provider import PackageVersionProvider


def create_app(version_provider: VersionProvider | None = None) -> FastAPI:
    provider = version_provider or PackageVersionProvider()
    app = FastAPI(title="YT Music Cross-Platform API", version=str(provider.current_version()))
    app.state.get_service_info = GetServiceInfo(provider)
    app.middleware("http")(add_security_headers)
    app.include_router(router)
    return app


app = create_app()
