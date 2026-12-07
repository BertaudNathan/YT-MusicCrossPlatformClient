from ytmusic_server.infrastructure.package_version_provider import PackageVersionProvider


def test_should_read_installed_package_version_when_asked() -> None:
    version = PackageVersionProvider().current_version()

    assert str(version) == "0.1.0"
