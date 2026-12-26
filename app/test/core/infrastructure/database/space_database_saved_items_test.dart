import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';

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
