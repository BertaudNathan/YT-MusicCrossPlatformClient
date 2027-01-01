from tests.fakes import FakeRadios, FakeVerifier
from ytmusic_server.application.start_radio import StartArtistRadio, StartTrackRadio
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import CatalogItemNotFound, TrackResult
from ytmusic_server.domain.radio import Radio

_RADIO = Radio((TrackResult(video_id="4D7u5KF7SP8", title="Get Lucky", type="song"),))
_ARTIST = "UCRr1xG_2WIDs18a6cIiCxeA"


def test_should_start_the_radio_of_a_track_once_the_token_is_verified() -> None:
    verifier, radios = FakeVerifier(), FakeRadios(_RADIO)

    outcome = StartTrackRadio(verifier, radios)("ya29.t", "4D7u5KF7SP8", "fr")

    assert outcome == _RADIO
    assert verifier.tokens == ["ya29.t"]
    assert radios.started == [("track", "4D7u5KF7SP8", "fr")]


def test_should_start_the_radio_of_an_artist() -> None:
    radios = FakeRadios(_RADIO)

    assert StartArtistRadio(FakeVerifier(), radios)("ya29.t", _ARTIST, "en") == _RADIO
    assert radios.started == [("artist", _ARTIST, "en")]


def test_should_report_a_missing_radio() -> None:
    radios = FakeRadios(CatalogItemNotFound())

    assert StartTrackRadio(FakeVerifier(), radios)("t", "x", "fr") == CatalogItemNotFound()


def test_should_start_nothing_for_a_rejected_token() -> None:
    verifier, radios = FakeVerifier(accepted=False), FakeRadios(_RADIO)

    assert StartTrackRadio(verifier, radios)("t", "4D7u5KF7SP8", "fr") == TokenRejected()
    assert StartArtistRadio(verifier, radios)("t", _ARTIST, "fr") == TokenRejected()
    assert radios.started == []
