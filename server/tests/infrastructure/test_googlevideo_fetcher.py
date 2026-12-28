import httpx2
import pytest

from tests.fakes import AUDIO
from ytmusic_server.domain.streams import ByteRange, YouTubeUnavailableError
from ytmusic_server.infrastructure.googlevideo_fetcher import GoogleVideoFetcher

_FILE = bytes(range(256)) * 4  # 1024 octets, comme AUDIO.size ≈ 1000


def _fetcher(
    sent: list[httpx2.Request], refuse_from: int | None = None, *, down: bool = False
) -> GoogleVideoFetcher:
    def handler(request: httpx2.Request) -> httpx2.Response:
        sent.append(request)
        if down:
            raise httpx2.ConnectError("unreachable")
        start, end = (int(n) for n in request.headers["Range"].removeprefix("bytes=").split("-"))
        if refuse_from is not None and start >= refuse_from:
            return httpx2.Response(403)
        return httpx2.Response(206, content=_FILE[start : end + 1])

    http = httpx2.Client(transport=httpx2.MockTransport(handler))
    return GoogleVideoFetcher(http, chunk=400)


def test_should_relay_the_range_in_chunks() -> None:
    sent: list[httpx2.Request] = []

    body = b"".join(_fetcher(sent).open(AUDIO, ByteRange(100, 999)))

    assert body == _FILE[100:1000]
    assert [r.headers["Range"] for r in sent] == [
        "bytes=100-499",
        "bytes=500-899",
        "bytes=900-999",
    ]


def test_should_send_the_headers_youtube_expects() -> None:
    sent: list[httpx2.Request] = []

    list(_fetcher(sent).open(AUDIO, ByteRange(0, 99)))

    assert str(sent[0].url) == AUDIO.url
    assert sent[0].headers["User-Agent"] == "Mozilla/5.0"
    # Sans compression : la taille relayée doit être celle annoncée.
    assert sent[0].headers["Accept-Encoding"] == "identity"


def test_should_ask_for_the_first_chunk_before_answering() -> None:
    sent: list[httpx2.Request] = []

    _fetcher(sent).open(AUDIO, ByteRange(0, 999))

    assert len(sent) == 1


def test_should_fail_before_answering_when_youtube_refuses() -> None:
    with pytest.raises(YouTubeUnavailableError):
        _fetcher([], refuse_from=0).open(AUDIO, ByteRange(0, 999))


def test_should_fail_before_answering_when_youtube_is_unreachable() -> None:
    with pytest.raises(YouTubeUnavailableError):
        _fetcher([], down=True).open(AUDIO, ByteRange(0, 999))


def test_should_stop_when_a_later_chunk_is_refused() -> None:
    chunks = _fetcher([], refuse_from=400).open(AUDIO, ByteRange(0, 999))

    with pytest.raises(YouTubeUnavailableError):
        list(chunks)


def _redirecting(sent: list[httpx2.Request], *locations: str) -> GoogleVideoFetcher:
    """googlevideo renvoie vers [locations], dans l'ordre, puis sert le fichier."""
    pending = list(locations)

    def handler(request: httpx2.Request) -> httpx2.Response:
        sent.append(request)
        if pending:
            return httpx2.Response(302, headers={"Location": pending.pop(0)})
        start, end = (int(n) for n in request.headers["Range"].removeprefix("bytes=").split("-"))
        return httpx2.Response(206, content=_FILE[start : end + 1])

    return GoogleVideoFetcher(httpx2.Client(transport=httpx2.MockTransport(handler)), chunk=400)


def test_should_follow_youtube_to_another_stream_server() -> None:
    sent: list[httpx2.Request] = []
    other = "https://rr5---sn-b.googlevideo.com/videoplayback?expire=1"

    body = b"".join(_redirecting(sent, other).open(AUDIO, ByteRange(0, 99)))

    assert body == _FILE[:100]
    assert str(sent[1].url) == other
    # Même plage et mêmes en-têtes sur le nouveau serveur.
    assert sent[1].headers["Range"] == "bytes=0-99"
    assert sent[1].headers["User-Agent"] == "Mozilla/5.0"


@pytest.mark.parametrize(
    "location",
    [
        "https://evil.example/videoplayback",
        "http://rr5---sn-b.googlevideo.com/videoplayback",
        "https://googlevideo.com.evil.example/videoplayback",
        "https://user@rr5---sn-b.googlevideo.com/videoplayback",
        "https://rr5---sn-b.googlevideo.com:8443/videoplayback",
    ],
)
def test_should_not_follow_youtube_outside_its_stream_servers(location: str) -> None:
    sent: list[httpx2.Request] = []

    with pytest.raises(YouTubeUnavailableError):
        _redirecting(sent, location).open(AUDIO, ByteRange(0, 99))

    assert len(sent) == 1


def test_should_give_up_after_a_few_redirects() -> None:
    sent: list[httpx2.Request] = []
    hop = "https://rr5---sn-b.googlevideo.com/videoplayback"

    with pytest.raises(YouTubeUnavailableError):
        _redirecting(sent, *[hop] * 10).open(AUDIO, ByteRange(0, 99))

    assert len(sent) == 4
