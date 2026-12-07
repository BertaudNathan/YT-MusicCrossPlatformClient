"""Version sémantique (SemVer MAJEUR.MINEUR.CORRECTIF), value object auto-validé."""

import re
from dataclasses import dataclass

_SEMVER = re.compile(r"(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)")


class InvalidVersionError(ValueError):
    """Levée quand une chaîne n'est pas une version SemVer valide."""


@dataclass(frozen=True, slots=True)
class SemanticVersion:
    major: int
    minor: int
    patch: int

    @classmethod
    def parse(cls, raw: str) -> "SemanticVersion":
        match = _SEMVER.fullmatch(raw)
        if match is None:
            raise InvalidVersionError("Version must follow MAJOR.MINOR.PATCH")
        major, minor, patch = (int(part) for part in match.groups())
        return cls(major, minor, patch)

    def __str__(self) -> str:
        return f"{self.major}.{self.minor}.{self.patch}"
