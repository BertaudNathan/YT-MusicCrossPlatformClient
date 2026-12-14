import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_kept_playlists.dart';

import '../library_samples.dart';
import 'kept_playlists_contract.dart';

SpaceDatabase _open() {
  final db = SpaceDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

void main() {
  group('DriftKeptPlaylists', () {
    keptPlaylistsContract(() async => DriftKeptPlaylists(_open()));

    test('should find the playlist again in the same space', () async {
      final db = _open();
      await DriftKeptPlaylists(db).keep(samplePlaylist);

      final reopened = await DriftKeptPlaylists(db).watch(running.id).first;

      expect(describePlaylist(reopened), describePlaylist(samplePlaylist));
    });

    test('should skip stored tracks that are no longer valid', () async {
      final db = _open();
      await DriftKeptPlaylists(db).keep(samplePlaylist);
      await db.customStatement(
        "INSERT INTO playlist_tracks VALUES ('PLGfGJFH5ltY8', 9, 'short', "
        "'X', '[]', NULL, NULL), ('PLGfGJFH5ltY8', 10, 'aaaaaaaaaaa', 'Y', "
        "'not json', -5, 'http://evil.example/a')",
      );

      final details = await DriftKeptPlaylists(db).watch(running.id).first;

      expect(details!.tracks, hasLength(3));
      final last = details.tracks.last;
      expect(last.artists, isEmpty);
      expect((last.duration, last.artwork), (null, null));
    });

    test('should not read a playlist whose description is invalid', () async {
      final db = _open();
      await DriftKeptPlaylists(db).keep(samplePlaylist);
      await db.customStatement(
        "UPDATE kept_playlists SET visibility = 'secret'",
      );

      expect(await DriftKeptPlaylists(db).watch(running.id).first, isNull);
    });

    test('should not read a playlist whose sync date is unreadable', () async {
      final db = _open();
      await DriftKeptPlaylists(db).keep(samplePlaylist);
      await db.customStatement(
        "UPDATE kept_playlists SET synced_at = 'yesterday'",
      );

      expect(await DriftKeptPlaylists(db).watch(running.id).first, isNull);
    });
  });
}
