import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/player/domain/player_panel_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/drift_player_panel_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/memory_player_panel_store.dart';

void _contract(Future<PlayerPanelStore> Function() open) {
  test('should start closed', () async {
    expect(await (await open()).opened(), isNull);
  });

  test('should remember which panel is open, then none', () async {
    final store = await open();

    for (final panel in [...PlayerPanel.values, null]) {
      await store.save(panel);
      expect(await store.opened(), panel);
    }
  });
}

void main() {
  group('MemoryPlayerPanelStore', () {
    _contract(() async => MemoryPlayerPanelStore());
  });

  group('DriftPlayerPanelStore', () {
    _contract(() async {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      return DriftPlayerPanelStore(db);
    });

    test('should still know after the app is reopened', () async {
      final dir = await Directory.systemTemp.createTemp('player_panel');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/space.sqlite');
      final first = SpaceDatabase(NativeDatabase(file));
      await DriftPlayerPanelStore(first).save(PlayerPanel.lyrics);
      await first.close();

      final reopened = SpaceDatabase(NativeDatabase(file));
      addTearDown(reopened.close);

      expect(
        await DriftPlayerPanelStore(reopened).opened(),
        PlayerPanel.lyrics,
      );
    });

    test('should read what was saved when only the queue had one', () async {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      for (final (saved, panel) in [
        ('true', PlayerPanel.queue),
        ('false', null),
      ]) {
        await db.saveSetting('player_queue_panel_open', saved);

        expect(await DriftPlayerPanelStore(db).opened(), panel);
      }
    });
  });
}
