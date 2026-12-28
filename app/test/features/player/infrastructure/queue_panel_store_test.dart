import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/player/domain/queue_panel_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/drift_queue_panel_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/memory_queue_panel_store.dart';

void _contract(Future<QueuePanelStore> Function() open) {
  test('should start closed', () async {
    expect(await (await open()).isOpen(), isFalse);
  });

  test('should remember the panel open, then closed', () async {
    final store = await open();

    await store.setOpen(open: true);
    expect(await store.isOpen(), isTrue);

    await store.setOpen(open: false);
    expect(await store.isOpen(), isFalse);
  });
}

void main() {
  group('MemoryQueuePanelStore', () {
    _contract(() async => MemoryQueuePanelStore());
  });

  group('DriftQueuePanelStore', () {
    _contract(() async {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      return DriftQueuePanelStore(db);
    });

    test('should still know after the app is reopened', () async {
      final dir = await Directory.systemTemp.createTemp('queue_panel');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/space.sqlite');
      final first = SpaceDatabase(NativeDatabase(file));
      await DriftQueuePanelStore(first).setOpen(open: true);
      await first.close();

      final reopened = SpaceDatabase(NativeDatabase(file));
      addTearDown(reopened.close);

      expect(await DriftQueuePanelStore(reopened).isOpen(), isTrue);
    });
  });
}
