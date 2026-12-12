from tests.fakes import FakeCatalog, FakeVerifier
from ytmusic_server.application.open_catalog_pages import OpenAlbum, OpenArtist
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.catalog import AlbumPage, ArtistPage, CatalogItemNotFound

_ALBUM = AlbumPage(album_id="MPREb_K8qWMWVqXGi", title="RAM")
_ARTIST = ArtistPage(artist_id="UCRr1xG_2WIDs18a6cIiCxeA", name="Daft Punk")


def test_should_open_an_album_once_the_token_is_verified() -> None:
    verifier, catalog = FakeVerifier(), FakeCatalog(album=_ALBUM)

    outcome = OpenAlbum(verifier, catalog)("ya29.t", "MPREb_K8qWMWVqXGi", "fr")

    assert outcome == _ALBUM
    assert verifier.tokens == ["ya29.t"]
    assert catalog.opened == [("album", "MPREb_K8qWMWVqXGi", "fr")]


def test_should_open_an_artist_once_the_token_is_verified() -> None:
    catalog = FakeCatalog(artist=_ARTIST)

    outcome = OpenArtist(FakeVerifier(), catalog)("ya29.t", "UCRr1xG_2WIDs18a6cIiCxeA", "en")

    assert outcome == _ARTIST
    assert catalog.opened == [("artist", "UCRr1xG_2WIDs18a6cIiCxeA", "en")]


def test_should_report_an_unknown_album() -> None:
    catalog = FakeCatalog(album=CatalogItemNotFound())

    assert OpenAlbum(FakeVerifier(), catalog)("t", "MPREb_x", "fr") == CatalogItemNotFound()


def test_should_open_nothing_for_a_rejected_token() -> None:
    catalog = FakeCatalog(album=_ALBUM, artist=_ARTIST)
    verifier = FakeVerifier(accepted=False)

    assert OpenAlbum(verifier, catalog)("t", "MPREb_x", "fr") == TokenRejected()
    assert OpenArtist(verifier, catalog)("t", "UC" + "a" * 22, "fr") == TokenRejected()
    assert catalog.opened == []
