"""Cache audio du serveur, de la requête au disque (US-PLAYER-11)."""

import logging
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from tests.fakes import FakeStreamFetcher, FakeStreamResolver, FakeVerifier
from ytmusic_server.api.main import create_app

_BEARER = {"Authorization": "Bearer ya29.access"}
_PATH = "/v1/streams/khnokW3Mw24"


class _Server:
    def __init__(self, folder: Path, *, accepted: bool = True) -> None:
        self.resolver, self.fetcher = FakeStreamResolver(), FakeStreamFetcher()
        app = create_app(
            token_verifier=FakeVerifier(accepted=accepted),
            stream_resolver=self.resolver,
            stream_fetcher=self.fetcher,
            env={"YTM_AUDIO_CACHE_DIR": str(folder), "YTM_AUDIO_CACHE_MAX_GB": "1"},
        )
        self.client = TestClient(app, raise_server_exceptions=False)


def test_should_serve_a_kept_track_without_youtube(tmp_path: Path) -> None:
    server = _Server(tmp_path)
    first = server.client.get(_PATH, headers=_BEARER)

    again = server.client.get(_PATH, headers=_BEARER)
    prepared = server.client.head(_PATH, headers=_BEARER)
    part = server.client.get(_PATH, headers={**_BEARER, "Range": "bytes=100-"})

    assert again.content == first.content == b"x" * 1000
    assert again.headers["content-type"] == "audio/webm"
    assert prepared.headers["content-length"] == "1000"
    assert part.status_code == 206
    assert part.headers["content-range"] == "bytes 100-999/1000"
    assert len(part.content) == 900
    assert len(server.resolver.asked) == len(server.fetcher.opened) == 1


def test_should_keep_a_track_asked_whole_with_a_range(tmp_path: Path) -> None:
    server = _Server(tmp_path)

    server.client.get(_PATH, headers={**_BEARER, "Range": "bytes=0-"})
    server.client.get(_PATH, headers=_BEARER)

    assert len(server.fetcher.opened) == 1


def test_should_not_keep_a_part_of_a_track(tmp_path: Path) -> None:
    server = _Server(tmp_path)

    server.client.get(_PATH, headers={**_BEARER, "Range": "bytes=100-"})

    assert list(tmp_path.iterdir()) == []


def test_should_refuse_a_range_outside_a_kept_track(tmp_path: Path) -> None:
    server = _Server(tmp_path)
    server.client.get(_PATH, headers=_BEARER)

    response = server.client.get(_PATH, headers={**_BEARER, "Range": "bytes=5000-"})

    assert response.status_code == 416


@pytest.mark.parametrize("headers", [{}, _BEARER], ids=["missing", "rejected"])
def test_should_require_a_valid_token_for_a_kept_track(
    tmp_path: Path, headers: dict[str, str]
) -> None:
    _Server(tmp_path).client.get(_PATH, headers=_BEARER)

    response = _Server(tmp_path, accepted=False).client.get(_PATH, headers=headers)

    assert response.status_code == 401


def test_should_not_log_which_track_is_kept(
    tmp_path: Path, caplog: pytest.LogCaptureFixture
) -> None:
    server = _Server(tmp_path)

    with caplog.at_level(logging.DEBUG):
        server.client.get(_PATH, headers=_BEARER)
        server.client.get(_PATH, headers=_BEARER)

    logged = " ".join(r.getMessage() for r in caplog.records if r.name.startswith("ytmusic"))
    assert "khnokW3Mw24" not in logged
    assert b"khnokW3Mw24".hex() not in logged
