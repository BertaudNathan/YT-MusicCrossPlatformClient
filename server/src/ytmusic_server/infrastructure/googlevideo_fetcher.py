"""Relais des octets d'un flux googlevideo.com (ADR 0011).

YouTube refuse les requêtes de plus de 10 Mo environ : la plage demandée est découpée. Le
premier morceau est demandé avant de répondre au client, pour qu'un refus devienne une
erreur 502 et non une réponse tronquée. YouTube renvoie parfois vers un autre de ses serveurs
de flux : la redirection n'est suivie que vers `https://*.googlevideo.com` (A10), quelques
fois au plus. L'URL du flux n'apparaît dans aucune erreur."""

from collections.abc import Iterator
from typing import Final
from urllib.parse import urlsplit

import httpx2

from ytmusic_server.domain.streams import AudioStream, ByteRange, YouTubeUnavailableError

CHUNK_BYTES: Final = 10 * 1024 * 1024
_TIMEOUT: Final = httpx2.Timeout(10.0, read=30.0)
_PARTIAL_CONTENT: Final = 206
_REDIRECTS: Final = frozenset({301, 302, 303, 307, 308})
_MAX_REDIRECTS: Final = 3
_STREAM_HOST: Final = ".googlevideo.com"


class GoogleVideoFetcher:
    """Implémente `StreamFetcher`."""

    def __init__(self, http: httpx2.Client, *, chunk: int = CHUNK_BYTES) -> None:
        self._http = http
        self._chunk = chunk

    def open(self, stream: AudioStream, byte_range: ByteRange) -> Iterator[bytes]:
        first, *rest = byte_range.split(self._chunk)
        response = self._request(stream, first)
        return self._relay(stream, response, rest)

    def _relay(
        self, stream: AudioStream, response: httpx2.Response, rest: list[ByteRange]
    ) -> Iterator[bytes]:
        yield from self._body(response)
        for part in rest:
            yield from self._body(self._request(stream, part))

    def _request(self, stream: AudioStream, part: ByteRange) -> httpx2.Response:
        headers = {
            **stream.headers,
            "Accept-Encoding": "identity",
            "Range": f"bytes={part.start}-{part.end}",
        }
        url = httpx2.URL(stream.url)
        for _ in range(_MAX_REDIRECTS + 1):
            response = self._send(url, headers)
            if response.status_code == _PARTIAL_CONTENT:
                return response
            response.close()
            if response.status_code not in _REDIRECTS:
                break
            url = _stream_server(url.join(response.headers.get("Location", "")))
        raise YouTubeUnavailableError(f"googlevideo answered HTTP {response.status_code}")

    def _send(self, url: httpx2.URL, headers: dict[str, str]) -> httpx2.Response:
        request = self._http.build_request("GET", url, headers=headers, timeout=_TIMEOUT)
        try:
            return self._http.send(request, stream=True)
        except httpx2.HTTPError as error:
            raise YouTubeUnavailableError(
                f"googlevideo unreachable ({type(error).__name__})"
            ) from None

    @staticmethod
    def _body(response: httpx2.Response) -> Iterator[bytes]:
        try:
            yield from response.iter_bytes()
        except httpx2.HTTPError as error:
            raise YouTubeUnavailableError(f"googlevideo dropped ({type(error).__name__})") from None
        finally:
            response.close()


def _stream_server(url: httpx2.URL) -> httpx2.URL:
    """[url] si c'est un serveur de flux de YouTube en HTTPS, sans identifiants ni port."""
    parts = urlsplit(str(url))
    if (
        parts.scheme != "https"
        or not (parts.hostname or "").endswith(_STREAM_HOST)
        or parts.username is not None
        or parts.port is not None
    ):
        raise YouTubeUnavailableError("googlevideo redirected outside its stream servers")
    return url
