import pytest
from fastapi.testclient import TestClient

from ytmusic_server.api.main import create_app
from ytmusic_server.domain.semantic_version import SemanticVersion


class FakeVersionProvider:
    def current_version(self) -> SemanticVersion:
        return SemanticVersion.parse("0.9.1")


@pytest.fixture
def client() -> TestClient:
    return TestClient(create_app(version_provider=FakeVersionProvider()))


def test_should_report_ok_when_health_is_requested(client: TestClient) -> None:
    response = client.get("/v1/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_should_expose_versions_when_info_is_requested(client: TestClient) -> None:
    response = client.get("/v1/info")

    assert response.status_code == 200
    assert response.json() == {"version": "0.9.1", "apiVersion": "v1"}


@pytest.mark.parametrize(
    ("header", "value"),
    [
        ("x-content-type-options", "nosniff"),
        ("x-frame-options", "DENY"),
        ("referrer-policy", "no-referrer"),
        ("cache-control", "no-store"),
    ],
)
def test_should_send_security_header_when_responding(
    client: TestClient, header: str, value: str
) -> None:
    response = client.get("/v1/health")

    assert response.headers[header] == value


def test_should_return_404_without_details_when_route_is_unknown(client: TestClient) -> None:
    response = client.get("/v1/unknown")

    assert response.status_code == 404
    assert response.json() == {"detail": "Not Found"}
