"""Cas d'usage : identifier le compte qui présente un jeton d'accès."""

from ytmusic_server.domain.account import AccountDirectory, AccountLookup


class GetCurrentAccount:
    def __init__(self, directory: AccountDirectory) -> None:
        self._directory = directory

    def __call__(self, access_token: str) -> AccountLookup:
        return self._directory.current(access_token)
