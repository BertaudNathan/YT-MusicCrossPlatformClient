from pathlib import Path

from fastapi.testclient import TestClient

from tests.fakes import FakeLyrics, FakeLyricsArchive, FakeVerifier
from ytmusic_server.api.main import create_app
from ytmusic_server.domain.catalog import CatalogItemNotFound
from ytmusic_server.domain.lyrics import Lyrics, LyricsLine, Song, TrackLyrics

_BEARER = {"Authorization": "Bearer ya29.access"}
_PATH = "/v1/tracks/4D7u5KF7SP8/lyrics"
_LYRICS = Lyrics((LyricsLine("A made-up line", 0), LyricsLine("Another", 950)), "Source: Example")


def _client(lyrics: FakeLyrics, verifier: FakeVerifier | None = None) -> TestClient:
    app = create_app(lyrics=lyrics, token_verifier=verifier or FakeVerifier(), env={})
    return TestClient(app, raise_server_exceptions=False)


def test_should_return_the_lyrics_of_a_track() -> None:
    source = FakeLyrics(TrackLyrics(_LYRICS, None))

    response = _client(source).get(_PATH, headers={**_BEARER, "Accept-Language": "fr"})

    assert response.status_code == 200
    assert response.json() == {
        "lines": [
            {"text": "A made-up line", "startMilliseconds": 0},
            {"text": "Another", "startMilliseconds": 950},
        ],
        "source": "Source: Example",
    }
    assert source.asked == [("4D7u5KF7SP8", "fr")]


def test_should_return_the_lyrics_of_the_archive_when_youtube_music_has_none() -> None:
    app = create_app(
        lyrics=FakeLyrics(TrackLyrics(None, Song("Some Song", "Jane Doe", 280))),
        lyrics_archive=FakeLyricsArchive(_LYRICS),
        token_verifier=FakeVerifier(),
        env={},
    )

    response = TestClient(app).get(_PATH, headers=_BEARER)

    assert response.status_code == 200
    assert response.json()["source"] == "Source: Example"


def test_should_answer_404_without_lyrics() -> None:
    response = _client(FakeLyrics(CatalogItemNotFound())).get(_PATH, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (404, "not_found")


def test_should_ask_nothing_for_a_rejected_token() -> None:
    source = FakeLyrics(TrackLyrics(_LYRICS, None))

    response = _client(source, FakeVerifier(accepted=False)).get(_PATH, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (401, "token_rejected")
    assert source.asked == []


def test_should_refuse_a_malformed_id() -> None:
    source = FakeLyrics(TrackLyrics(_LYRICS, None))

    response = _client(source).get("/v1/tracks/short/lyrics", headers=_BEARER)

    assert response.status_code == 422
    assert source.asked == []


def test_should_answer_502_when_youtube_music_is_unavailable() -> None:
    response = _client(FakeLyrics(None)).get(_PATH, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (502, "oauth_unavailable")


def test_should_answer_503_when_sign_in_is_not_configured() -> None:
    client = TestClient(create_app(lyrics=FakeLyrics(TrackLyrics(_LYRICS, None)), env={}))

    response = client.get(_PATH, headers=_BEARER)

    assert (response.status_code, response.json()["code"]) == (503, "oauth_not_configured")


def test_should_keep_timed_lyrics_beside_the_audio_cache(tmp_path: Path) -> None:
    source = FakeLyrics(TrackLyrics(_LYRICS, None))
    env = {"YTM_AUDIO_CACHE_DIR": str(tmp_path), "YTM_AUDIO_CACHE_MAX_GB": "1"}
    client = TestClient(create_app(lyrics=source, token_verifier=FakeVerifier(), env=env))

    first = client.get(_PATH, headers=_BEARER)
    again = client.get(_PATH, headers=_BEARER)

    assert again.json() == first.json()
    assert len(source.asked) == 1
