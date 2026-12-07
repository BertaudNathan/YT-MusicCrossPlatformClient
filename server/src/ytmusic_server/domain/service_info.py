"""Informations publiques sur le service, utilisées par l'app pour vérifier la compatibilité."""

from dataclasses import dataclass
from typing import Final, Protocol

from ytmusic_server.domain.semantic_version import SemanticVersion

API_VERSION: Final = "v1"


@dataclass(frozen=True, slots=True)
class ServiceInfo:
    version: SemanticVersion
    api_version: str


class VersionProvider(Protocol):
    """Fournit la version déployée du serveur (implémentée dans l'infrastructure)."""

    def current_version(self) -> SemanticVersion: ...
