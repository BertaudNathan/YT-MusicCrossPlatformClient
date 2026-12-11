"""Relais des octets d'un flux googlevideo.com (ADR 0011).

YouTube refuse les requêtes de plus de 10 Mo environ : la plage demandée est découpée. Le
premier morceau est demandé avant de répondre au client, pour qu'un refus devienne une
erreur 502 et non une réponse tronquée. L'URL du flux n'apparaît dans aucune erreur."""

from collections.abc import Iterator
from typing import Final

import httpx2

from ytmusic_server.domain.streams import AudioStream, ByteRange, YouTubeUnavailableError

CHUNK_BYTES: Final = 10 * 1024 * 1024
_TIMEOUT: Final = httpx2.Timeout(10.0, read=30.0)
_PARTIAL_CONTENT: Final = 206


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
        request = self._http.build_request("GET", stream.url, headers=headers, timeout=_TIMEOUT)
        try:
            response = self._http.send(request, stream=True)
        except httpx2.HTTPError as error:
            raise YouTubeUnavailableError(
                f"googlevideo unreachable ({type(error).__name__})"
            ) from None
        if response.status_code != _PARTIAL_CONTENT:
            response.close()
            raise YouTubeUnavailableError(f"googlevideo answered HTTP {response.status_code}")
        return response

    @staticmethod
    def _body(response: httpx2.Response) -> Iterator[bytes]:
        try:
            yield from response.iter_bytes()
        except httpx2.HTTPError as error:
            raise YouTubeUnavailableError(f"googlevideo dropped ({type(error).__name__})") from None
        finally:
            response.close()
