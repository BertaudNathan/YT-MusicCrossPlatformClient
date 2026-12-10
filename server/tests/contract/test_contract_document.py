"""Le contrat est un OpenAPI 3.1 valide et suit les règles de rédaction de l'ADR 0007."""

import re

import pytest
from openapi_spec_validator import validate as validate_openapi

from tests.contract.contract import Json, contract, escape, operations, resolve, validate

_CAMEL_CASE = re.compile(r"^[a-z][a-zA-Z0-9]+$")
_OPERATION_IDS = [op["operationId"] for _, _, op in operations()]


def test_should_be_a_valid_openapi_3_1_document() -> None:
    validate_openapi(contract())

    assert contract()["openapi"].startswith("3.1.")


def test_should_give_each_operation_a_unique_camel_case_id() -> None:
    assert len(set(_OPERATION_IDS)) == len(_OPERATION_IDS)
    assert all(_CAMEL_CASE.fullmatch(op_id) for op_id in _OPERATION_IDS)


@pytest.mark.parametrize(("method", "path", "op"), operations(), ids=_OPERATION_IDS)
def test_should_document_each_operation(method: str, path: str, op: Json) -> None:
    declared_tags = {tag["name"] for tag in contract()["tags"]}

    assert op["summary"] and op["description"]
    assert op["tags"] and set(op["tags"]) <= declared_tags
    assert "default" in op["responses"], "erreur inattendue (500) non décrite"


@pytest.mark.parametrize(("method", "path", "op"), operations(), ids=_OPERATION_IDS)
def test_should_share_every_error_response(method: str, path: str, op: Json) -> None:
    for status, response in op["responses"].items():
        if not status.startswith("2"):
            assert response.keys() == {"$ref"}, f"{status} décrite en ligne"
            described, _ = resolve(response, "")
            assert described["content"].keys() == {"application/problem+json"}


def test_should_close_every_object_schema() -> None:
    for name, schema in contract()["components"]["schemas"].items():
        if schema.get("type") == "object" and name != "Problem":
            assert schema.get("additionalProperties") is False, f"{name} est ouvert"


def _examples() -> list[tuple[str, str, Json]]:
    """(pointeur du schéma, nom, exemple) de chaque exemple rattaché à un contenu."""
    found: list[tuple[str, str, Json]] = []

    def visit(node: object, pointer: str) -> None:
        if isinstance(node, dict):
            if "schema" in node and "examples" in node:
                for name, example in node["examples"].items():
                    found.append((f"{pointer}/schema", name, resolve(example, "")[0]))
            for key, child in node.items():
                visit(child, f"{pointer}/{escape(key)}")
        elif isinstance(node, list):
            for index, child in enumerate(node):
                visit(child, f"{pointer}/{index}")

    visit(contract(), "#")
    return found


@pytest.mark.parametrize(("pointer", "name", "example"), _examples())
def test_should_give_valid_examples(pointer: str, name: str, example: Json) -> None:
    validate(example["value"], pointer)
