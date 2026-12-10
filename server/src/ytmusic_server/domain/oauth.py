"""Connexion Google par code (flux « appareil », RFC 8628), relayée par le serveur (ADR 0003).

Le serveur ne stocke aucun jeton : ces objets ne vivent que le temps d'une requête. Les
jetons et le code d'appareil sont exclus de `repr` pour ne jamais finir dans un journal.
"""

from dataclasses import dataclass, field
from enum import StrEnum
from typing import Protocol


@dataclass(frozen=True, slots=True)
class DeviceAuthorization:
    """Code à afficher à l'utilisateur et code d'appareil à présenter pendant l'attente."""

    device_code: str = field(repr=False)
    user_code: str
    verification_url: str
    expires_in: int
    interval: int


@dataclass(frozen=True, slots=True)
class TokenGrant:
    """Jetons délivrés par Google. `refresh_token` n'est pas toujours renvoyé."""

    access_token: str = field(repr=False)
    expires_in: int
    refresh_token: str | None = field(default=None, repr=False)


class PollStatus(StrEnum):
    """Réponses de Google tant que l'utilisateur n'a pas validé le code."""

    PENDING = "pending"
    SLOW_DOWN = "slow_down"
    DENIED = "denied"
    EXPIRED = "expired"


@dataclass(frozen=True, slots=True)
class Granted:
    """L'utilisateur a validé le code : les jetons sont disponibles."""

    grant: TokenGrant


@dataclass(frozen=True, slots=True)
class RefreshRejected:
    """Google refuse le jeton de rafraîchissement (révoqué, expiré) : reconnexion nécessaire."""


type PollOutcome = PollStatus | Granted
type RefreshOutcome = TokenGrant | RefreshRejected


class OAuthUnavailableError(Exception):
    """Google injoignable ou réponse inattendue : panne technique, pas un refus."""


class OAuthGateway(Protocol):
    """Accès aux points OAuth de Google (implémenté dans l'infrastructure)."""

    def request_device_code(self) -> DeviceAuthorization: ...

    def poll(self, device_code: str) -> PollOutcome: ...

    def refresh(self, refresh_token: str) -> RefreshOutcome: ...

    def revoke(self, token: str) -> None:
        """Révoque l'autorisation ; un jeton déjà invalide n'est pas une erreur."""
        ...
