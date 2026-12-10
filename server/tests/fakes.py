"""Doubles partagés par les tests de l'API et du contrat."""

from ytmusic_server.domain.account import AccountLookup, TokenAccepted, TokenCheck, TokenRejected
from ytmusic_server.domain.catalog import SearchFilter, SearchQuery, SearchResults
from ytmusic_server.domain.oauth import (
    DeviceAuthorization,
    OAuthUnavailableError,
    PollOutcome,
    PollStatus,
    RefreshOutcome,
    TokenGrant,
)
from ytmusic_server.domain.semantic_version import SemanticVersion

AUTHORIZATION = DeviceAuthorization(
    device_code="AH-device",
    user_code="ABCD-EFGH",
    verification_url="https://www.google.com/device",
    expires_in=1800,
    interval=5,
)
GRANT = TokenGrant(access_token="ya29.access", expires_in=3599, refresh_token="1//refresh")


class FakeGateway:
    def __init__(
        self,
        poll: PollOutcome = PollStatus.PENDING,
        refresh: RefreshOutcome = GRANT,
        *,
        unavailable: bool = False,
    ) -> None:
        self._poll = poll
        self._refresh = refresh
        self._unavailable = unavailable
        self.revoked: list[str] = []

    def request_device_code(self) -> DeviceAuthorization:
        self._fail_if_unavailable()
        return AUTHORIZATION

    def poll(self, device_code: str) -> PollOutcome:
        self._fail_if_unavailable()
        return self._poll

    def refresh(self, refresh_token: str) -> RefreshOutcome:
        self._fail_if_unavailable()
        return self._refresh

    def revoke(self, token: str) -> None:
        self._fail_if_unavailable()
        self.revoked.append(token)

    def _fail_if_unavailable(self) -> None:
        if self._unavailable:
            raise OAuthUnavailableError("Google OAuth unreachable")


class FakeDirectory:
    def __init__(self, outcome: AccountLookup | None) -> None:
        self._outcome = outcome
        self.tokens: list[str] = []

    def current(self, access_token: str) -> AccountLookup:
        self.tokens.append(access_token)
        if self._outcome is None:
            raise OAuthUnavailableError("YouTube unreachable")
        return self._outcome


class FakeVersionProvider:
    def current_version(self) -> SemanticVersion:
        return SemanticVersion.parse("0.9.1")


class FakeCatalog:
    """Catalogue factice : renvoie `outcome`, ou lève si `outcome` vaut None."""

    def __init__(self, outcome: SearchResults | None = None) -> None:
        self._outcome = outcome
        self.searches: list[tuple[str, SearchFilter, str]] = []

    def search(
        self, query: SearchQuery, search_filter: SearchFilter, language: str
    ) -> SearchResults:
        self.searches.append((query.text, search_filter, language))
        if self._outcome is None:
            raise OAuthUnavailableError("YouTube Music unreachable")
        return self._outcome


class FakeVerifier:
    """Vérificateur de jeton factice : accepte, refuse, ou lève si `accepted` vaut None."""

    def __init__(self, *, accepted: bool | None = True) -> None:
        self._accepted = accepted
        self.tokens: list[str] = []

    def verify(self, access_token: str) -> TokenCheck:
        self.tokens.append(access_token)
        if self._accepted is None:
            raise OAuthUnavailableError("Google unreachable")
        return TokenAccepted() if self._accepted else TokenRejected()
