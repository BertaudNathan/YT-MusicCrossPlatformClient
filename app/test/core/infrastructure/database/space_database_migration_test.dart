import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';

void main() {
  test('should add the recent searches to a version 1 space', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(
          'CREATE TABLE space_settings (name TEXT NOT NULL PRIMARY KEY, '
          'value TEXT NOT NULL)',
        )
        ..execute(
          "INSERT INTO space_settings VALUES ('last_opened_at', "
          "'2026-12-01T00:00:00.000Z')",
        )
        ..execute('PRAGMA user_version = 1'),
    );
    final db = SpaceDatabase(executor);
    addTearDown(db.close);

    await db
        .into(db.recentSearchEntries)
        .insert(
          RecentSearchEntriesCompanion.insert(searchText: 'x', folded: 'x'),
        );

    expect(await db.select(db.recentSearchEntries).get(), hasLength(1));
    expect(await db.lastOpenedAt(), DateTime.utc(2026, 12));
    expect(Variable.withInt(db.schemaVersion).value, 2);
  });
}
