from tests.fakes import FakeLibrary
from ytmusic_server.application.get_library import GetLibrary
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.library import Library, LikedTrack

_LIBRARY = Library.of([], [LikedTrack(video_id="5NV6Rdv1a3I", title="Get Lucky")])


def test_should_read_the_library_of_the_token_owner() -> None:
    library = FakeLibrary(_LIBRARY)

    assert GetLibrary(library)("ya29.t") == _LIBRARY
    assert library.tokens == ["ya29.t"]


def test_should_report_a_rejected_token() -> None:
    assert GetLibrary(FakeLibrary(TokenRejected()))("ya29.t") == TokenRejected()
