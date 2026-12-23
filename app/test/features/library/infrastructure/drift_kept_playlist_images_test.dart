import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_kept_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_kept_playlist_images.dart';

import '../library_samples.dart';
import '../playlist_samples.dart';
import 'kept_playlist_images_contract.dart';

SpaceDatabase _open() {
  final db = SpaceDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

void main() {
  group('DriftKeptPlaylistImages', () {
    keptPlaylistImagesContract(() async => DriftKeptPlaylistImages(_open()));

    test('should find the image again in the same space', () async {
      final db = _open();
      await DriftKeptPlaylistImages(db).keep(running.id, sampleImage());

      final images = await DriftKeptPlaylistImages(db).watch().first;

      expect(images[running.id]?.bytes, samplePng);
    });

    test('should skip an image that is no longer valid', () async {
      final db = _open();
      await DriftKeptPlaylistImages(db).keep(running.id, sampleImage());
      await db.customStatement("UPDATE playlist_images SET image = x'0102'");

      expect(await DriftKeptPlaylistImages(db).watch().first, isEmpty);
    });

    test(
      'should forget the image of a playlist gone from the account',
      () async {
        final db = _open();
        final images = DriftKeptPlaylistImages(db);
        await images.keep(running.id, sampleImage());
        await images.keep(party.id, sampleImage());

        await DriftKeptLibrary(db)
            .keep(Library(syncedAt: syncedAt, playlists: [party]));

        expect((await images.watch().first).keys, [party.id]);
      },
    );
  });
}
