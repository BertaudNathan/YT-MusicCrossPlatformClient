import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';

/// Tables des titres aimés et des titres de playlist, telles qu'en version 10.
const _playlistTracksV10 =
    'CREATE TABLE playlist_tracks (playlist_id TEXT NOT NULL, '
    'position INTEGER NOT NULL, video_id TEXT NOT NULL, title TEXT NOT NULL, '
    'artists TEXT NOT NULL, duration_seconds INTEGER, artwork TEXT, '
    'item_id TEXT, PRIMARY KEY (playlist_id, position))';

/// Table des titres aimés, telle que créée de la version 5 à la 11.
const _likedTracksV5 =
    'CREATE TABLE liked_tracks (video_id TEXT NOT NULL PRIMARY KEY, '
    'position INTEGER NOT NULL, title TEXT NOT NULL, artists TEXT NOT NULL, '
    'duration_seconds INTEGER, artwork TEXT)';

void main() {
  test(
    'should add the saved albums and artists to a version 10 space',
    () async {
      final executor = NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(
            'CREATE TABLE space_settings (name TEXT NOT NULL PRIMARY KEY, '
            'value TEXT NOT NULL)',
          )
          ..execute(_likedTracksV5)
          ..execute(_playlistTracksV10)
          ..execute('PRAGMA user_version = 10'),
      );
      final db = SpaceDatabase(executor);
      addTearDown(db.close);

      await db
          .into(db.savedItemEntries)
          .insert(
            SavedItemEntriesCompanion.insert(
              kind: 'album',
              itemId: 'MPREb_bHfHGoy7vuv',
              title: 'Random Access Memories',
              savedAt: DateTime.utc(2026, 12, 18),
            ),
          );

      expect(await db.select(db.savedItemEntries).get(), hasLength(1));
    },
  );
}
