"""Lecture du contrat `docs/api/openapi.json` et validation des réponses (ADR 0007)."""

import json
from functools import cache
from pathlib import Path
from typing import Any, Final

from httpx2 import Response
from jsonschema import Draft202012Validator
from referencing import Registry, Resource
from referencing.jsonschema import DRAFT202012

CONTRACT_PATH: Final = Path(__file__).parents[3] / "docs" / "api" / "openapi.json"
_URI: Final = "urn:ytmusic:contract"
METHODS: Final = ("get", "put", "post", "delete", "patch", "head", "options", "trace")

type Json = dict[str, Any]


@cache
def contract() -> Json:
    document: Json = json.loads(CONTRACT_PATH.read_text(encoding="utf-8"))
    return document


def operations() -> list[tuple[str, str, Json]]:
    """(méthode, chemin, opération) de chaque opération du contrat."""
    return [
        (method, path, item[method])
        for path, item in contract()["paths"].items()
        for method in METHODS
        if method in item
    ]


def operation(operation_id: str) -> tuple[str, str, Json]:
    return next(op for op in operations() if op[2]["operationId"] == operation_id)


def resolve(node: Json, pointer: str) -> tuple[Json, str]:
    """Suit un éventuel `$ref` interne ; renvoie l'objet et son pointeur JSON."""
    while "$ref" in node:
        pointer = node["$ref"]
        node = contract()
        for part in pointer.removeprefix("#/").split("/"):
            node = node[part.replace("~1", "/").replace("~0", "~")]
    return node, pointer


def escape(part: str) -> str:
    return part.replace("~", "~0").replace("/", "~1")


def validate(instance: object, pointer: str) -> None:
    """Valide `instance` contre le schéma situé à `pointer` dans le contrat."""
    registry: Registry[Any] = Registry().with_resource(
        _URI, Resource.from_contents(contract(), default_specification=DRAFT202012)
    )
    validator = Draft202012Validator({"$ref": f"{_URI}{pointer}"}, registry=registry)
    validator.validate(instance)


def assert_conforms(response: Response, operation_id: str) -> None:
    """La réponse a un statut, des en-têtes et un corps documentés pour l'opération."""
    method, path, op = operation(operation_id)
    status = str(response.status_code)
    key = status if status in op["responses"] else "default"
    base = f"#/paths/{escape(path)}/{method}/responses/{key}"
    described, pointer = resolve(op["responses"][key], base)
    _assert_headers(response, described, pointer)
    content = described.get("content")
    if content is None or method == "head":
        assert response.content == b"", f"{operation_id} {status}: corps inattendu"
        return
    media_type = response.headers["content-type"].split(";")[0]
    assert media_type in content, f"{operation_id} {status}: type {media_type} non documenté"
    if media_type.startswith("audio/"):
        return  # octets du fichier audio : rien à valider contre un schéma JSON
    validate(response.json(), f"{pointer}/content/{escape(media_type)}/schema")


def _assert_headers(response: Response, described: Json, pointer: str) -> None:
    for name, header in described.get("headers", {}).items():
        spec, header_pointer = resolve(header, f"{pointer}/headers/{escape(name)}")
        value = response.headers.get(name)
        if spec.get("required"):
            assert value is not None, f"en-tête {name} manquant"
        if value is not None:
            validate(value, f"{header_pointer}/schema")
