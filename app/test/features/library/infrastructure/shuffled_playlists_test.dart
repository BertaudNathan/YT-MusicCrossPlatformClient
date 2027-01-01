import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/shuffled_playlists.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_shuffled_playlists.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_shuffled_playlists.dart';

import '../library_samples.dart';

void _contract(ShuffledPlaylists Function() open) {
  test('should play a playlist in order until told otherwise', () async {
    expect(await open().isShuffled(running.id), isFalse);
  });

  test('should remember each playlist apart', () async {
    final store = open();

    await store.setShuffled(running.id, shuffled: true);
    expect(await store.isShuffled(running.id), isTrue);
    expect(await store.isShuffled(party.id), isFalse);
    expect(await store.isShuffled(LibraryId.likedPlaylist), isFalse);

    await store.setShuffled(running.id, shuffled: false);
    expect(await store.isShuffled(running.id), isFalse);
  });
}

void main() {
  group('MemoryShuffledPlaylists', () {
    _contract(MemoryShuffledPlaylists.new);
  });

  group('DriftShuffledPlaylists', () {
    SpaceDatabase memory() {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      return db;
    }

    _contract(() => DriftShuffledPlaylists(memory()));

    test('should keep nothing of a playlist back in order', () async {
      final db = memory();
      final store = DriftShuffledPlaylists(db);
      await store.setShuffled(running.id, shuffled: true);

      await store.setShuffled(running.id, shuffled: false);

      expect(await db.select(db.spaceSettings).get(), isEmpty);
    });

    test('should still know after the app is reopened', () async {
      final dir = await Directory.systemTemp.createTemp('shuffled');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/space.sqlite');
      final first = SpaceDatabase(NativeDatabase(file));
      await DriftShuffledPlaylists(first)
          .setShuffled(running.id, shuffled: true);
      await first.close();

      final reopened = SpaceDatabase(NativeDatabase(file));
      addTearDown(reopened.close);

      expect(
        await DriftShuffledPlaylists(reopened).isShuffled(running.id),
        isTrue,
      );
    });
  });
}
