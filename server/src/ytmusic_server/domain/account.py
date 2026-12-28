"""Compte YouTube connecté, identifié par sa chaîne (ADR 0003).

Données personnelles : exclues de `repr` pour ne jamais finir dans un journal.
"""

from dataclasses import dataclass, field
from typing import Protocol


@dataclass(frozen=True, slots=True)
class AccountProfile:
    """Chaîne choisie par l'utilisateur sur l'écran de consentement (compte de marque compris)."""

    channel_id: str = field(repr=False)
    name: str = field(repr=False)


@dataclass(frozen=True, slots=True)
class NoChannel:
    """Le compte n'a pas de chaîne YouTube : il ne peut pas être identifié."""


@dataclass(frozen=True, slots=True)
class TokenRejected:
    """Google refuse le jeton d'accès (expiré, révoqué) : l'app doit le rafraîchir."""


type AccountLookup = AccountProfile | NoChannel | TokenRejected


@dataclass(frozen=True, slots=True)
class TokenAccepted:
    """Jeton valide, émis pour le client OAuth du projet avec la portée YouTube."""


type TokenCheck = TokenAccepted | TokenRejected


class AccountDirectory(Protocol):
    """Retrouve le compte propriétaire d'un jeton d'accès (implémenté dans l'infrastructure)."""

    def current(self, access_token: str) -> AccountLookup: ...


class TokenVerifier(Protocol):
    """Vérifie qu'un jeton d'accès vient d'une session de l'app, sans quota YouTube.

    Lève `OAuthUnavailableError` si Google est injoignable."""

    def verify(self, access_token: str) -> TokenCheck: ...
