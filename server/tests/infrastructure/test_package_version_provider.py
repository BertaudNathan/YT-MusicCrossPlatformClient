import tomllib
from pathlib import Path

from ytmusic_server.infrastructure.package_version_provider import PackageVersionProvider

_PYPROJECT = Path(__file__).parents[2] / "pyproject.toml"


def test_should_read_installed_package_version_when_asked() -> None:
    # Source unique de la version : pyproject.toml, changé à chaque release.
    expected = tomllib.loads(_PYPROJECT.read_text(encoding="utf-8"))["project"]["version"]

    version = PackageVersionProvider().current_version()

    assert str(version) == expected
