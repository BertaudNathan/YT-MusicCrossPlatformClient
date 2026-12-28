"""Photo d'un artiste par ytmusicapi (`get_artist`), sans compte (ADR 0027).

Toute réponse est une entrée externe : une page incomprise, ou une image hors des domaines de
Google, ne donne pas de photo."""

from collections.abc import Callable, Mapping
from contextlib import AbstractContextManager
from typing import Final, Protocol

from pydantic import ValidationError

from ytmusic_server.domain.catalog import Artwork
from ytmusic_server.infrastructure.ytmusic_catalog import open_ytmusic, unavailable_on_error
from ytmusic_server.infrastructure.ytmusic_models import Illustrated

# La photo ne dépend pas de la langue : une pour tous les comptes.
_LANGUAGE: Final = "en"


class ArtistClient(Protocol):
    def get_artist(self, channelId: str) -> Mapping[str, object]: ...  # noqa: N803


type ArtistClientFactory = Callable[[str], AbstractContextManager[ArtistClient]]


class YTMusicPortraits:
    """Implémente `ArtistPortraitSource`."""

    def __init__(self, open_client: ArtistClientFactory = open_ytmusic) -> None:
        self._open = open_client

    def portrait(self, artist_id: str) -> Artwork | None:
        with unavailable_on_error(), self._open(_LANGUAGE) as client:
            try:
                raw = client.get_artist(artist_id)
            except KeyError:
                # ytmusicapi lève `KeyError` quand YouTube Music ne connaît pas la page.
                return None
        try:
            return Illustrated.model_validate(raw).artwork()
        except ValidationError:
            return None
