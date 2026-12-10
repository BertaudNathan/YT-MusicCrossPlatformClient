import asyncio
import json

from fastapi.exceptions import RequestValidationError
from starlette.exceptions import HTTPException
from starlette.requests import Request

from ytmusic_server.api.problems import http_error_handler, validation_error_handler

_REQUEST = Request({"type": "http", "method": "GET", "path": "/", "headers": []})


def test_should_hide_an_unexpected_routing_error_behind_a_500() -> None:
    response = asyncio.run(http_error_handler(_REQUEST, HTTPException(418)))

    assert response.status_code == 500
    assert json.loads(bytes(response.body))["code"] == "internal_error"


def test_should_point_to_the_refused_field_without_echoing_it() -> None:
    error = RequestValidationError(
        [{"loc": ("body", "a/b~c"), "msg": "Field required", "input": "s3cr3t"}]
    )

    response = asyncio.run(validation_error_handler(_REQUEST, error))

    body = json.loads(bytes(response.body))
    assert body["errors"] == [{"pointer": "#/a~1b~0c", "detail": "Field required"}]
    assert "s3cr3t" not in bytes(response.body).decode()


def test_should_name_a_refused_query_parameter_or_header() -> None:
    error = RequestValidationError(
        [
            {"loc": ("query", "q"), "msg": "Field required"},
            {"loc": ("header", "accept-language"), "msg": "Too long"},
        ]
    )

    response = asyncio.run(validation_error_handler(_REQUEST, error))

    assert json.loads(bytes(response.body))["errors"] == [
        {"parameter": "q", "detail": "Field required"},
        {"parameter": "accept-language", "detail": "Too long"},
    ]
