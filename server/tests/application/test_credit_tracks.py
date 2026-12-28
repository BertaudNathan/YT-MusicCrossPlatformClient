from collections.abc import Iterable, Mapping

from ytmusic_server.application.credit_tracks import CreditTracks
from ytmusic_server.domain.catalog import ArtistCredit, Artwork
from ytmusic_server.domain.track_credits import TrackCredits

_DAFT_ID = "UCRr1xG_2WIDs18a6cIiCxeA"
_PHARRELL_ID = "UCQrGy1Ho1XUYpWpNlOz2xXQ"
_PORTRAIT = Artwork.of("https://lh3.googleusercontent.com/daft=w1080-h1080")

_LUCKY = TrackCredits(
    artists=(
        ArtistCredit("Daft Punk", _DAFT_ID),
        ArtistCredit("Pharrell Williams", _PHARRELL_ID),
        ArtistCredit("Nile Rodgers"),
    ),
    album_title="Random Access Memories",
    album_id="MPREb_K8qWMWVqXGi",
)


class _Known[V]:
    def __init__(self, known: Mapping[str, V]) -> None:
        self._known = dict(known)
        self.asked: list[list[str]] = []

    def __call__(self, keys: Iterable[str]) -> dict[str, V]:
        wanted = list(keys)
        self.asked.append(wanted)
        return {key: self._known[key] for key in wanted if key in self._known}


def test_should_give_each_artist_its_portrait_when_known() -> None:
    portraits = _Known({_DAFT_ID: _PORTRAIT, _PHARRELL_ID: None})
    credit = CreditTracks(_Known({"5NV6Rdv1a3I": _LUCKY}), portraits)

    credited = credit(["5NV6Rdv1a3I", "IluRBvnYMoY"])

    assert list(credited) == ["5NV6Rdv1a3I"]
    assert credited["5NV6Rdv1a3I"].artists == (
        ArtistCredit("Daft Punk", _DAFT_ID, _PORTRAIT),
        ArtistCredit("Pharrell Williams", _PHARRELL_ID),
        ArtistCredit("Nile Rodgers"),
    )
    assert credited["5NV6Rdv1a3I"].album_id == "MPREb_K8qWMWVqXGi"


def test_should_ask_each_artist_once_for_every_track() -> None:
    again = TrackCredits(artists=(ArtistCredit("Daft Punk", _DAFT_ID),))
    portraits: _Known[Artwork | None] = _Known({})
    credit = CreditTracks(_Known({"5NV6Rdv1a3I": _LUCKY, "IluRBvnYMoY": again}), portraits)

    credit(["5NV6Rdv1a3I", "IluRBvnYMoY"])

    assert portraits.asked == [[_DAFT_ID, _PHARRELL_ID]]
