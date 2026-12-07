from ytmusic_server.application.get_service_info import GetServiceInfo
from ytmusic_server.domain.semantic_version import SemanticVersion
from ytmusic_server.domain.service_info import API_VERSION


class FakeVersionProvider:
    def current_version(self) -> SemanticVersion:
        return SemanticVersion.parse("2.3.4")


def test_should_return_provided_version_and_api_version_when_called() -> None:
    use_case = GetServiceInfo(FakeVersionProvider())

    info = use_case()

    assert str(info.version) == "2.3.4"
    assert info.api_version == API_VERSION
