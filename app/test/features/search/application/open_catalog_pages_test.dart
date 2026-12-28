import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/application/open_catalog_pages.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';

import 'catalog_page_fakes.dart';

void main() {
  group('OpenAlbum', () {
    test('should open the album in the app language', () async {
      final pages = FakeCatalogPages();

      final album = await OpenAlbum(pages)(
        sampleAlbumId,
        languageCode: 'fr',
      ).first;

      expect(
        album.fold((a) => a.title, (f) => f.code),
        'Random Access Memories',
      );
      expect(pages.opened, [(sampleAlbumId, 'fr')]);
    });

    test('should pass the failure on', () async {
      final pages = FakeCatalogPages()..failure = SearchFailure.notFound;

      final album = await OpenAlbum(pages)(
        sampleAlbumId,
        languageCode: 'en',
      ).first;

      expect(album, isA<Err<Object, SearchFailure>>());
    });
  });

  group('OpenArtist', () {
    test('should open the artist in the app language', () async {
      final pages = FakeCatalogPages();

      final artist = await OpenArtist(pages)(
        sampleArtistId,
        languageCode: 'en',
      ).first;

      expect(artist.fold((a) => a.name, (f) => f.code), 'Daft Punk');
      expect(pages.opened, [(sampleArtistId, 'en')]);
    });
  });
}
