import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/infrastructure/drift_stats_artworks.dart';

import '../stats_fakes.dart';

const _video = '5NV6Rdv1a3I';
const _page = 'UCRr1xG_2WIDs18a6cIiCxeA';
const _cover = 'https://lh3.googleusercontent.com/cover';
const _photo = 'https://lh3.googleusercontent.com/photo';

String _credits({String page = _page, String? photo = _photo}) =>
    '[{"name":"Daft Punk","pageId":"$page"'
    '${photo == null ? '' : ',"artwork":"$photo"'}}]';

final YearlyStats _stats = const YearlyStatsCalculator()(2026, [
  listeningOf(1, startedAt: DateTime.utc(2026, 6)),
]);

void main() {
  late SpaceDatabase db;

  setUp(() => db = SpaceDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<(String?, String?)> found() async {
    final StatsArtworks(:tracks, :artists) = await DriftStatsArtworks(db)
        .of(_stats);
    return (
      tracks.values.firstOrNull?.uri.toString(),
      artists[_page]?.uri.toString(),
    );
  }

  Future<void> like({
    String video = _video,
    String? cover = _cover,
    String? artists,
  }) => db
      .into(db.likedTrackEntries)
      .insert(
        LikedTrackEntriesCompanion.insert(
          videoId: video,
          position: 0,
          title: 'Get Lucky',
          artists: artists ?? _credits(),
          artwork: Value(cover),
        ),
      );

  group('DriftStatsArtworks', () {
    test('should find nothing on an empty device', () async {
      expect(await found(), (null, null));
    });

    test('should find the images of a liked track', () async {
      await like();

      expect(await found(), (_cover, _photo));
    });

    test('should find the photo on another track of the artist', () async {
      await like(video: 'aaaaaaaaaaa');

      expect(await found(), (null, _photo));
    });

    test('should find the images of a playlist track', () async {
      await db
          .into(db.playlistTrackEntries)
          .insert(
            PlaylistTrackEntriesCompanion.insert(
              playlistId: 'PL1',
              position: 0,
              videoId: _video,
              title: 'Get Lucky',
              artists: _credits(),
              artwork: const Value(_cover),
            ),
          );

      expect(await found(), (_cover, _photo));
    });

    test('should find the images of a downloaded track', () async {
      await db
          .into(db.downloadEntries)
          .insert(
            DownloadEntriesCompanion.insert(
              videoId: _video,
              title: 'Get Lucky',
              artists: _credits(),
              artwork: const Value(_cover),
              status: 'done',
              requestedAt: '2026-06-01T00:00:00Z',
            ),
          );

      expect(await found(), (_cover, _photo));
    });

    test('should find the photo of a saved artist', () async {
      await db
          .into(db.savedItemEntries)
          .insert(
            SavedItemEntriesCompanion.insert(
              kind: 'artist',
              itemId: _page,
              title: 'Daft Punk',
              artwork: const Value(_photo),
              savedAt: DateTime.utc(2026),
            ),
          );

      expect(await found(), (null, _photo));
    });

    test('should ignore an image that Google does not serve', () async {
      await like(
        cover: 'https://evil.example/cover',
        artists: _credits(photo: 'http://evil.example/photo'),
      );

      expect(await found(), (null, null));
    });

    test('should not mistake an artist for another', () async {
      // « _ » vaut n'importe quel caractère dans une recherche SQL.
      await like(artists: _credits(page: _page.replaceAll('_', 'x')));

      expect(await found(), (_cover, null));
    });
  });
}
