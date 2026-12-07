"""Exporte le schéma OpenAPI dans `openapi.json`, commité pour rendre visible en revue
tout changement de contrat avec l'app (docs/conventions/ci-cd.md)."""

import json
import sys
from collections.abc import Sequence
from pathlib import Path

from ytmusic_server.api.main import create_app


def render_openapi() -> str:
    schema = create_app().openapi()
    return json.dumps(schema, indent=2, sort_keys=True, ensure_ascii=False) + "\n"


def main(argv: Sequence[str]) -> None:
    Path(argv[0]).write_text(render_openapi(), encoding="utf-8", newline="\n")


if __name__ == "__main__":  # pragma: no cover
    main(sys.argv[1:])
