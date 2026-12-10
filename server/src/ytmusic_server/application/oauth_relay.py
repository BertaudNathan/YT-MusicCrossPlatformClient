"""Cas d'usage du relais de connexion Google par code (ADR 0003)."""

from ytmusic_server.domain.oauth import (
    DeviceAuthorization,
    OAuthGateway,
    PollOutcome,
    RefreshOutcome,
)


class StartDeviceSignIn:
    """Demande à Google un code à afficher à l'utilisateur."""

    def __init__(self, gateway: OAuthGateway) -> None:
        self._gateway = gateway

    def __call__(self) -> DeviceAuthorization:
        return self._gateway.request_device_code()


class PollDeviceSignIn:
    """Vérifie si l'utilisateur a validé le code sur la page Google."""

    def __init__(self, gateway: OAuthGateway) -> None:
        self._gateway = gateway

    def __call__(self, device_code: str) -> PollOutcome:
        return self._gateway.poll(device_code)


class RefreshAccessToken:
    """Échange un jeton de rafraîchissement contre un nouveau jeton d'accès."""

    def __init__(self, gateway: OAuthGateway) -> None:
        self._gateway = gateway

    def __call__(self, refresh_token: str) -> RefreshOutcome:
        return self._gateway.refresh(refresh_token)


class RevokeToken:
    """Retire à l'app l'accès au compte, à la déconnexion (US-AUTH-05)."""

    def __init__(self, gateway: OAuthGateway) -> None:
        self._gateway = gateway

    def __call__(self, token: str) -> None:
        self._gateway.revoke(token)
