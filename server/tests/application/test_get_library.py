from collections.abc import Iterable, Mapping

from tests.fakes import FakeLibrary
from ytmusic_server.application.get_library import GetLibrary
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import ArtistCredit
from ytmusic_server.domain.library import Library, LibraryPlaylist, LikedTrack
from ytmusic_server.domain.track_credits import TrackCredits

_LUCKY = LikedTrack(video_id="5NV6Rdv1a3I", title="Get Lucky")
_GIVE = LikedTrack(video_id="IluRBvnYMoY", title="Give Life Back to Music")
_PLAYLIST = LibraryPlaylist(playlist_id="PLx1", title="X", track_count=0, visibility="public")
_RAM = TrackCredits(
    artists=(ArtistCredit("Daft Punk", "UCRr1xG_2WIDs18a6cIiCxeA"),),
    album_title="Random Access Memories",
    album_id="MPREb_K8qWMWVqXGi",
)


class _Credit:
    def __init__(self, known: Mapping[str, TrackCredits]) -> None:
        self._known = known
        self.asked: list[list[str]] = []

    def __call__(self, video_ids: Iterable[str]) -> Mapping[str, TrackCredits]:
        asked = list(video_ids)
        self.asked.append(asked)
        return {video_id: self._known[video_id] for video_id in asked if video_id in self._known}


def test_should_read_the_library_of_the_token_owner() -> None:
    library = FakeLibrary(Library.of([_PLAYLIST], [_LUCKY]))

    read = GetLibrary(library, _Credit({}))("ya29.t")

    assert read == Library.of([_PLAYLIST], [_LUCKY])
    assert library.tokens == ["ya29.t"]


def test_should_credit_the_liked_tracks_it_knows() -> None:
    credit = _Credit({"5NV6Rdv1a3I": _RAM})

    read = GetLibrary(FakeLibrary(Library.of([], [_LUCKY, _GIVE])), credit)("ya29.t")

    assert isinstance(read, Library)
    assert [track.credits for track in read.liked_tracks] == [_RAM, None]
    assert credit.asked == [["5NV6Rdv1a3I", "IluRBvnYMoY"]]


def test_should_report_a_rejected_token() -> None:
    assert GetLibrary(FakeLibrary(TokenRejected()), _Credit({}))("ya29.t") == TokenRejected()
