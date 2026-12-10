from ytmusic_server.domain.oauth import DeviceAuthorization, TokenGrant


def test_should_hide_tokens_when_a_grant_is_printed() -> None:
    grant = TokenGrant(access_token="ya29.secret", expires_in=3599, refresh_token="1//refresh")

    assert "ya29.secret" not in repr(grant)
    assert "1//refresh" not in repr(grant)


def test_should_hide_device_code_when_an_authorization_is_printed() -> None:
    authorization = DeviceAuthorization(
        device_code="AH-secret",
        user_code="ABCD-EFGH",
        verification_url="https://www.google.com/device",
        expires_in=1800,
        interval=5,
    )

    assert "AH-secret" not in repr(authorization)
    assert "ABCD-EFGH" in repr(authorization)
