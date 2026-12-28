import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_kept_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_kept_playlists.dart';

import '../library_samples.dart';
import 'kept_library_contract.dart';

SpaceDatabase _open() {
  final db = SpaceDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

void main() {
  group('DriftKeptLibrary', () {
    keptLibraryContract(() async => DriftKeptLibrary(_open()));

    test('should find the library again in the same space', () async {
      final db = _open();
      await DriftKeptLibrary(db).keep(sampleLibrary);

      final reopened = await DriftKeptLibrary(db).watch().first;

      expect(describe(reopened), describe(sampleLibrary));
    });

    test('should keep the artist pages of a liked track', () async {
      final db = _open();
      await db.customStatement('''
        INSERT INTO liked_tracks
          (video_id, position, title, artists, duration_seconds, artwork)
          VALUES ('5NV6Rdv1a3I', 0, 'Get Lucky',
          '[{"name":"Daft Punk","pageId":"UCRr1xG_2WIDs18a6cIiCxeA"},
            {"name":"","pageId":null},{"name":"Pharrell","pageId":7}]',
          NULL, NULL)
        ''');
      await db.saveSetting(
        DriftKeptLibrary.syncedAtSetting,
        syncedAt.toIso8601String(),
      );

      final library = await DriftKeptLibrary(db).watch().first;

      expect(library!.likedTracks.single.artists, const [
        Credit('Daft Punk', pageId: 'UCRr1xG_2WIDs18a6cIiCxeA'),
        Credit('Pharrell'),
      ]);
    });

    test('should skip stored rows that are no longer valid', () async {
      final db = _open();
      await DriftKeptLibrary(db).keep(sampleLibrary);
      await db.customStatement(
        "INSERT INTO library_playlists VALUES ('bad id!', 9, 'X', 1, "
        "'private', NULL), ('PLsecret', 10, 'Y', 1, 'secret', NULL), "
        "('PLnegative', 11, 'Z', -1, 'public', NULL)",
      );
      await db.customStatement(
        'INSERT INTO liked_tracks '
        '(video_id, position, title, artists, duration_seconds, artwork) '
        "VALUES ('short', 9, 'X', '[]', NULL, NULL), "
        "('aaaaaaaaaaa', 10, 'Y', 'not json', -5, 'http://evil.example/a')",
      );

      final library = await DriftKeptLibrary(db).watch().first;

      expect(library!.playlists, hasLength(2));
      final last = library.likedTracks.last;
      expect(library.likedTracks, hasLength(3));
      expect(last.artists, isEmpty);
      expect((last.duration, last.artwork), (null, null));
    });

    test('should forget the opened playlists gone from the library', () async {
      final db = _open();
      final playlists = DriftKeptPlaylists(db);
      await playlists.keep(samplePlaylist);
      await DriftKeptLibrary(db).keep(sampleLibrary);
      expect(await playlists.watch(running.id).first, isNotNull);

      await DriftKeptLibrary(db)
          .keep(Library(syncedAt: syncedAt, playlists: [party]));

      expect(await playlists.watch(running.id).first, isNull);
      expect(await db.select(db.playlistTrackEntries).get(), isEmpty);
    });

    test('should know no library when the sync date is unreadable', () async {
      final db = _open();
      await db.saveSetting(DriftKeptLibrary.syncedAtSetting, 'yesterday');

      expect(await DriftKeptLibrary(db).watch().first, isNull);
    });
  });
}
