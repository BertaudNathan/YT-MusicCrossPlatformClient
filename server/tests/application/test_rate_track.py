from tests.fakes import FakeRatings
from ytmusic_server.application.rate_track import RateTrack
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.library import Rated


def test_should_rate_the_track_with_the_token_of_the_account() -> None:
    ratings = FakeRatings(Rated())

    assert RateTrack(ratings)("ya29.t", "5NV6Rdv1a3I", liked=False) == Rated()
    assert ratings.asked == [("ya29.t", "5NV6Rdv1a3I", False)]


def test_should_report_a_rejected_token() -> None:
    assert (
        RateTrack(FakeRatings(TokenRejected()))("t", "5NV6Rdv1a3I", liked=True) == TokenRejected()
    )
