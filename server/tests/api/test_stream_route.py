import logging

import pytest
from fastapi.testclient import TestClient

from tests.fakes import FakeStreamFetcher, FakeStreamResolver, FakeVerifier
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.streams import (
    AudioContainer,
    AudioFormat,
    AudioQuality,
    ByteRange,
    Resolution,
    TrackUnavailable,
    YouTubeBlockedError,
)

_BEARER = {"Authorization": "Bearer ya29.access"}
_PATH = "/v1/streams/khnokW3Mw24"


def _client(
    resolver: FakeStreamResolver | None = None,
    fetcher: FakeStreamFetcher | None = None,
    verifier: FakeVerifier | None = None,
) -> TestClient:
    app = create_app(
        token_verifier=verifier or FakeVerifier(),
        stream_resolver=resolver or FakeStreamResolver(),
        stream_fetcher=fetcher or FakeStreamFetcher(),
        env={},
    )
    return TestClient(app, raise_server_exceptions=False)


def test_should_relay_the_whole_track() -> None:
    resolver, fetcher = FakeStreamResolver(), FakeStreamFetcher()

    response = _client(resolver, fetcher).get(_PATH, headers=_BEARER)

    assert response.status_code == 200
    assert response.content == b"x" * 1000
    assert response.headers["content-type"] == "audio/webm"
    assert response.headers["content-length"] == "1000"
    assert response.headers["accept-ranges"] == "bytes"
    assert response.headers["cache-control"] == "no-store"
    assert "content-range" not in response.headers
    assert resolver.asked == [("khnokW3Mw24", AudioFormat(AudioContainer.WEBM))]
    assert fetcher.opened == [ByteRange(0, 999)]


def test_should_relay_the_requested_range() -> None:
    response = _client().get(_PATH, headers={**_BEARER, "Range": "bytes=100-"})

    assert response.status_code == 206
    assert response.headers["content-range"] == "bytes 100-999/1000"
    assert response.headers["content-length"] == "900"


def test_should_resolve_the_requested_container() -> None:
    resolver = FakeStreamResolver()

    _client(resolver).get(_PATH, params={"container": "mp4"}, headers=_BEARER)

    assert resolver.asked == [("khnokW3Mw24", AudioFormat(AudioContainer.MP4))]


@pytest.mark.parametrize(
    ("headers", "accepted"), [({}, True), (_BEARER, False)], ids=["missing", "rejected"]
)
def test_should_require_a_valid_token(headers: dict[str, str], accepted: bool) -> None:
    resolver = FakeStreamResolver()

    response = _client(resolver, verifier=FakeVerifier(accepted=accepted)).get(
        _PATH, headers=headers
    )

    assert response.status_code == 401
    assert resolver.asked == []


def test_should_report_an_unavailable_track() -> None:
    outcome: Resolution = TrackUnavailable()

    response = _client(FakeStreamResolver(outcome)).get(_PATH, headers=_BEARER)

    assert response.status_code == 404
    assert response.json()["code"] == "track_unavailable"


def test_should_refuse_a_range_outside_the_file() -> None:
    response = _client().get(_PATH, headers={**_BEARER, "Range": "bytes=5000-"})

    assert response.status_code == 416
    assert response.json()["code"] == "range_not_satisfiable"
    assert response.headers["content-range"] == "bytes */1000"


@pytest.mark.parametrize(
    ("path", "params", "headers"),
    [
        ("/v1/streams/khnokW3Mw2", {}, {}),
        ("/v1/streams/khnokW3Mw2!", {}, {}),
        (_PATH, {"container": "flac"}, {}),
        (_PATH, {"quality": "lossless"}, {}),
        (_PATH, {}, {"Range": "bytes=0-1,5-9"}),
    ],
)
def test_should_refuse_an_invalid_request(
    path: str, params: dict[str, str], headers: dict[str, str]
) -> None:
    resolver = FakeStreamResolver()

    response = _client(resolver).get(path, params=params, headers={**_BEARER, **headers})

    assert response.status_code == 422
    assert resolver.asked == []


@pytest.mark.parametrize(
    ("client", "code"),
    [
        (lambda: _client(FakeStreamResolver(None)), "youtube_unavailable"),
        (lambda: _client(fetcher=FakeStreamFetcher(available=False)), "youtube_unavailable"),
        (lambda: _client(verifier=FakeVerifier(accepted=None)), "oauth_unavailable"),
    ],
    ids=["resolution", "relay", "google"],
)
def test_should_report_an_upstream_failure(client: object, code: str) -> None:
    response = client().get(_PATH, headers=_BEARER)  # type: ignore[operator]

    assert response.status_code == 502
    assert response.json()["code"] == code


@pytest.mark.parametrize("method", ["GET", "HEAD"])
def test_should_tell_when_to_ask_again_once_youtube_blocks_the_server(method: str) -> None:
    client = _client(FakeStreamResolver(YouTubeBlockedError(retry_after=89.2)))

    response = client.request(method, _PATH, headers=_BEARER)

    assert response.status_code == 503
    assert response.headers["retry-after"] == "90"


def test_should_name_the_block_in_the_error() -> None:
    response = _client(FakeStreamResolver(YouTubeBlockedError(60))).get(_PATH, headers=_BEARER)

    assert response.json()["code"] == "youtube_blocked"


def test_should_need_the_oauth_client_to_check_tokens() -> None:
    app = create_app(stream_resolver=FakeStreamResolver(), env={})

    response = TestClient(app).get(_PATH, headers=_BEARER)

    assert response.status_code == 503


def test_should_not_log_which_track_is_played(caplog: pytest.LogCaptureFixture) -> None:
    with caplog.at_level(logging.DEBUG):
        _client().get(_PATH, headers=_BEARER)

    # Les journaux du client de test (httpx2) écrivent l'URL demandée : seuls ceux du serveur.
    server = " ".join(r.getMessage() for r in caplog.records if r.name.startswith("ytmusic"))
    assert server
    assert "khnokW3Mw24" not in server
    assert "googlevideo" not in server


def test_should_prepare_the_track_without_relaying_it() -> None:
    resolver, fetcher = FakeStreamResolver(), FakeStreamFetcher()

    response = _client(resolver, fetcher).head(_PATH, headers=_BEARER)

    assert response.status_code == 200
    assert response.content == b""
    assert response.headers["content-type"] == "audio/webm"
    assert response.headers["content-length"] == "1000"
    assert response.headers["accept-ranges"] == "bytes"
    assert resolver.asked == [("khnokW3Mw24", AudioFormat(AudioContainer.WEBM))]
    assert fetcher.opened == []


def test_should_prepare_the_requested_container() -> None:
    resolver = FakeStreamResolver()

    _client(resolver).head(_PATH, params={"container": "mp4"}, headers=_BEARER)

    assert resolver.asked == [("khnokW3Mw24", AudioFormat(AudioContainer.MP4))]


def test_should_require_a_valid_token_to_prepare() -> None:
    resolver = FakeStreamResolver()

    response = _client(resolver).head(_PATH)

    assert response.status_code == 401
    assert resolver.asked == []


@pytest.mark.parametrize(
    ("outcome", "status"), [(TrackUnavailable(), 404), (None, 502)], ids=["unavailable", "youtube"]
)
def test_should_report_why_the_track_cannot_be_prepared(
    outcome: Resolution | None, status: int
) -> None:
    response = _client(FakeStreamResolver(outcome)).head(_PATH, headers=_BEARER)

    assert response.status_code == status


def test_should_resolve_the_requested_quality() -> None:
    resolver = FakeStreamResolver()

    _client(resolver).get(_PATH, params={"container": "mp4", "quality": "low"}, headers=_BEARER)

    assert resolver.asked == [("khnokW3Mw24", AudioFormat(AudioContainer.MP4, AudioQuality.LOW))]


def test_should_prepare_the_requested_quality() -> None:
    resolver = FakeStreamResolver()

    _client(resolver).head(_PATH, params={"quality": "normal"}, headers=_BEARER)

    assert resolver.asked == [
        ("khnokW3Mw24", AudioFormat(AudioContainer.WEBM, AudioQuality.NORMAL))
    ]
