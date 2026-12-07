"""Cas d'usage : obtenir la version du serveur et de l'API."""

from ytmusic_server.domain.service_info import API_VERSION, ServiceInfo, VersionProvider


class GetServiceInfo:
    def __init__(self, version_provider: VersionProvider) -> None:
        self._version_provider = version_provider

    def __call__(self) -> ServiceInfo:
        return ServiceInfo(
            version=self._version_provider.current_version(),
            api_version=API_VERSION,
        )
