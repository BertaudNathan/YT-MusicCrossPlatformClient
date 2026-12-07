import json
from pathlib import Path

from ytmusic_server.api.openapi_export import main, render_openapi

_COMMITTED_SCHEMA = Path(__file__).parents[2] / "openapi.json"


def test_should_match_committed_schema_when_contract_is_unchanged() -> None:
    expected = _COMMITTED_SCHEMA.read_text(encoding="utf-8")

    assert render_openapi() == expected, (
        "openapi.json est périmé : lancer "
        "`uv run python -m ytmusic_server.api.openapi_export openapi.json`"
    )


def test_should_render_stable_json_ending_with_newline() -> None:
    rendered = render_openapi()

    assert rendered.endswith("}\n")
    assert json.loads(rendered)["paths"].keys() >= {"/v1/health", "/v1/info"}


def test_should_write_schema_to_given_path(tmp_path: Path) -> None:
    target = tmp_path / "schema.json"

    main([str(target)])

    assert target.read_text(encoding="utf-8") == render_openapi()


def test_should_write_lf_line_endings_when_run_on_windows(tmp_path: Path) -> None:
    target = tmp_path / "schema.json"

    main([str(target)])

    assert b"\r" not in target.read_bytes()
