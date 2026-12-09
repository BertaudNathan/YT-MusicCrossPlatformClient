import logging

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient

from ytmusic_server.api.access_log import ACCESS_LOGGER_NAME, log_access, truncate_ip
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.semantic_version import SemanticVersion

BEARER_VALUE = "ya29.fake-access-token"
QUERY_VALUE = "fake-refresh-secret"


class FakeVersionProvider:
    def current_version(self) -> SemanticVersion:
        return SemanticVersion.parse("0.9.1")


def _client(host: str = "203.0.113.42") -> TestClient:
    app = create_app(version_provider=FakeVersionProvider(), env={})
    return TestClient(app, client=(host, 50000))


def _access_records(caplog: pytest.LogCaptureFixture) -> list[logging.LogRecord]:
    return [r for r in caplog.records if r.name == ACCESS_LOGGER_NAME]


@pytest.mark.parametrize(
    ("raw", "expected"),
    [
        ("203.0.113.42", "203.0.113.0"),
        ("2001:db8:abcd:1234:5678::1", "2001:db8:abcd::"),
        ("::ffff:203.0.113.42", "203.0.113.0"),
        ("testclient", "-"),
        ("", "-"),
        (None, "-"),
    ],
)
def test_should_truncate_ip_when_formatting_client_address(raw: str | None, expected: str) -> None:
    assert truncate_ip(raw) == expected


def test_should_log_one_record_without_secrets_when_request_carries_token_and_query(
    caplog: pytest.LogCaptureFixture,
) -> None:
    caplog.set_level(logging.INFO, logger=ACCESS_LOGGER_NAME)

    _client().get(
        f"/v1/health?refresh={QUERY_VALUE}",
        headers={"Authorization": f"Bearer {BEARER_VALUE}"},
    )

    records = _access_records(caplog)
    assert len(records) == 1
    message = records[0].getMessage()
    assert message == "203.0.113.0 GET /v1/health 200"
    assert "203.0.113.42" not in message
    assert BEARER_VALUE not in message
    assert QUERY_VALUE not in message
    assert "?" not in message


def test_should_expose_fields_when_logging_access(caplog: pytest.LogCaptureFixture) -> None:
    caplog.set_level(logging.INFO, logger=ACCESS_LOGGER_NAME)

    _client("2001:db8:abcd:1234::7").get("/v1/info")

    record = _access_records(caplog)[0]
    assert record.__dict__["client_ip"] == "2001:db8:abcd::"
    assert record.__dict__["method"] == "GET"
    assert record.__dict__["path"] == "/v1/info"
    assert record.__dict__["status"] == 200


def test_should_log_status_when_route_is_unknown(caplog: pytest.LogCaptureFixture) -> None:
    caplog.set_level(logging.INFO, logger=ACCESS_LOGGER_NAME)

    _client().get("/v1/unknown?token=abc")

    assert _access_records(caplog)[0].getMessage() == "203.0.113.0 GET /v1/unknown 404"


def test_should_log_route_template_when_path_has_parameters(
    caplog: pytest.LogCaptureFixture,
) -> None:
    caplog.set_level(logging.INFO, logger=ACCESS_LOGGER_NAME)
    app = FastAPI()
    app.middleware("http")(log_access)

    @app.get("/v1/items/{item_id}")
    def _item(item_id: str) -> dict[str, str]:
        return {"id": item_id}

    TestClient(app, client=("198.51.100.9", 1)).get("/v1/items/UCfake-channel-id")

    message = _access_records(caplog)[0].getMessage()
    assert message == "198.51.100.0 GET /v1/items/{item_id} 200"


def test_should_log_500_and_reraise_when_handler_fails(caplog: pytest.LogCaptureFixture) -> None:
    caplog.set_level(logging.INFO, logger=ACCESS_LOGGER_NAME)
    app = FastAPI()
    app.middleware("http")(log_access)

    @app.get("/v1/boom")
    def _boom() -> None:
        raise RuntimeError

    with pytest.raises(RuntimeError):
        TestClient(app, client=("198.51.100.9", 1)).get("/v1/boom")

    assert _access_records(caplog)[0].getMessage() == "198.51.100.0 GET /v1/boom 500"
