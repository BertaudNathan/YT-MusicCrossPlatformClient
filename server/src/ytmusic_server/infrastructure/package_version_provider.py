"""Lit la version depuis les métadonnées du paquet installé (source unique : pyproject.toml)."""

from importlib.metadata import version

from ytmusic_server.domain.semantic_version import SemanticVersion

_PACKAGE_NAME = "ytmusic-server"


class PackageVersionProvider:
    def current_version(self) -> SemanticVersion:
        return SemanticVersion.parse(version(_PACKAGE_NAME))
