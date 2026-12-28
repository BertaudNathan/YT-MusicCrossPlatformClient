import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';

import '../library_samples.dart';

Map<String, Object?> _body({
  Object? artists = const [
    {
      'name': 'Daft Punk',
      'artistId': 'UCRr1xG_2WIDs18a6cIiCxeA',
      'artwork': 'https://lh3.googleusercontent.com/daft=w1080',
    },
    {
      'name': 'Pharrell Williams',
      'artistId': 'UCQrGy1Ho1XUYpWpNlOz2xXQ',
      'artwork': null,
    },
  ],
  Object? albumTitle = 'Random Access Memories',
  Object? albumId = 'MPREb_K8qWMWVqXGi',
}) => {
  'videoId': '5NV6Rdv1a3I',
  'title': 'Get Lucky',
  'artists': artists,
  'albumTitle': albumTitle,
  'albumId': albumId,
  'durationSeconds': 248,
  'artwork': null,
};

void main() {
  group('accountTrackFrom', () {
    test('should read the artists and the album with their pages', () {
      final track = accountTrackFrom(_body());

      expect(track?.artists, [daftPunk, pharrell]);
      expect(track?.album, randomAccessMemories);
    });

    test('should keep the names of pages with a malformed id', () {
      final track = accountTrackFrom(
        _body(
          artists: [
            {
              'name': 'Daft Punk',
              'artistId': '../etc',
              'artwork': 'http://evil.example/a.jpg',
            },
          ],
          albumId: 'MPREb_<script>',
        ),
      );

      expect(track?.artists, [const Credit('Daft Punk')]);
      expect(track?.album, const Credit('Random Access Memories'));
    });

    test('should have no album without a title, as for a clip', () {
      expect(accountTrackFrom(_body(albumTitle: null))?.album, isNull);
      expect(accountTrackFrom(_body(albumTitle: ''))?.album, isNull);
    });

    test('should read back what accountTrackJson wrote', () {
      final track = accountTrackFrom(_body())!;

      final again = accountTrackFrom(accountTrackJson(track));

      expect(again?.artists, track.artists);
      expect(again?.album, track.album);
    });
  });

  group('credits in the local base', () {
    test('should give back the artists and their pages', () {
      expect(artistsOf(creditsJson([daftPunk, pharrell])), [
        daftPunk,
        pharrell,
      ]);
    });

    test('should give back the album and its page', () {
      expect(albumOf(albumJson(randomAccessMemories)), randomAccessMemories);
      expect(albumOf(albumJson(null)), isNull);
      expect(albumOf(null), isNull);
    });

    test('should forget a page whose id is not valid any more', () {
      const bad = Credit('Daft Punk', pageId: 'MPREb_K8qWMWVqXGi');
      expect(artistsOf(creditsJson([bad])), [const Credit('Daft Punk')]);
      const badAlbum = Credit('RAM', pageId: 'UCRr1xG_2WIDs18a6cIiCxeA');
      expect(albumOf(albumJson(badAlbum)), const Credit('RAM'));
    });

    test('should forget a portrait that is not a Google image', () {
      const raw = '[{"name":"Daft Punk","artwork":"http://evil.example/a"}]';
      expect(artistsOf(raw), [const Credit('Daft Punk')]);
    });

    test('should read nothing from a damaged value', () {
      expect(artistsOf('{oops'), isEmpty);
      expect(albumOf('[1]'), isNull);
    });
  });
}
