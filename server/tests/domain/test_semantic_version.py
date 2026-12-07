import pytest

from ytmusic_server.domain.semantic_version import InvalidVersionError, SemanticVersion


def test_should_parse_major_minor_patch_when_version_is_valid() -> None:
    version = SemanticVersion.parse("1.12.3")

    assert (version.major, version.minor, version.patch) == (1, 12, 3)


def test_should_render_same_text_when_converted_to_string() -> None:
    assert str(SemanticVersion.parse("0.1.0")) == "0.1.0"


@pytest.mark.parametrize("raw", ["", "1.2", "1.2.3.4", "a.b.c", "01.2.3", "-1.2.3", " 1.2.3"])
def test_should_reject_version_when_format_is_invalid(raw: str) -> None:
    with pytest.raises(InvalidVersionError):
        SemanticVersion.parse(raw)
