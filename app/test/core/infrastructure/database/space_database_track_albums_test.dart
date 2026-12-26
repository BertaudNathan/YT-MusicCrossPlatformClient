import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';

void main() {
  test('should give an album to the tracks of a version 11 space', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(
          'CREATE TABLE liked_tracks (video_id TEXT NOT NULL PRIMARY KEY, '
          'position INTEGER NOT NULL, title TEXT NOT NULL, '
          'artists TEXT NOT NULL, duration_seconds INTEGER, artwork TEXT)',
        )
        ..execute(
          'CREATE TABLE playlist_tracks (playlist_id TEXT NOT NULL, '
          'position INTEGER NOT NULL, video_id TEXT NOT NULL, '
          'title TEXT NOT NULL, artists TEXT NOT NULL, '
          'duration_seconds INTEGER, artwork TEXT, item_id TEXT, '
          'PRIMARY KEY (playlist_id, position))',
        )
        ..execute(
          "INSERT INTO liked_tracks VALUES ('5NV6Rdv1a3I', 0, 'Get Lucky', "
          "'[]', NULL, NULL)",
        )
        ..execute(
          "INSERT INTO playlist_tracks VALUES ('PLGfGJFH5ltY8', 0, "
          "'5NV6Rdv1a3I', 'Get Lucky', '[]', NULL, NULL, NULL)",
        )
        ..execute('PRAGMA user_version = 11'),
    );
    final db = SpaceDatabase(executor);
    addTearDown(db.close);

    final liked = await db.select(db.likedTrackEntries).getSingle();
    final inPlaylist = await db.select(db.playlistTrackEntries).getSingle();

    expect((liked.title, liked.album), ('Get Lucky', null));
    expect((inPlaylist.title, inPlaylist.album), ('Get Lucky', null));
  });
}
