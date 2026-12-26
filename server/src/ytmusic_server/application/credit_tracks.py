"""Cas d'usage : donner leur album et leurs artistes, avec leur photo, aux titres aimés et à
ceux des playlists (ADR 0027), que l'API YouTube Data ne donne pas.

Les crédits des titres d'abord, puis la photo de chacun de leurs artistes, une fois pour tous
les titres : un artiste revient souvent d'un titre à l'autre."""

from collections.abc import Iterable, Mapping
from dataclasses import replace

from ytmusic_server.domain.catalog import ArtistCredit, Artwork
from ytmusic_server.domain.track_credits import Lookup, TrackCredits


class CreditTracks:
    """Implémente `Crediting`."""

    def __init__(
        self, credits_of: Lookup[TrackCredits], portraits_of: Lookup[Artwork | None]
    ) -> None:
        self._credits_of = credits_of
        self._portraits_of = portraits_of

    def __call__(self, video_ids: Iterable[str]) -> dict[str, TrackCredits]:
        known = dict(self._credits_of(video_ids))
        artist_ids = dict.fromkeys(
            artist.artist_id
            for credited in known.values()
            for artist in credited.artists
            if artist.artist_id is not None
        )
        portraits = self._portraits_of(artist_ids) if artist_ids else {}
        return {
            video_id: replace(
                credited, artists=tuple(_portrayed(a, portraits) for a in credited.artists)
            )
            for video_id, credited in known.items()
        }


def _portrayed(artist: ArtistCredit, portraits: Mapping[str, Artwork | None]) -> ArtistCredit:
    if artist.artist_id is None:
        return artist
    return replace(artist, artwork=portraits.get(artist.artist_id))
