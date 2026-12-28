import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_saved_items.dart';

import 'saved_items_contract.dart';

void main() {
  late SpaceDatabase db;

  setUp(() => db = SpaceDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('DriftSavedItems', () {
    savedItemsContract(() async => DriftSavedItems(db));

    test('should skip a row whose id is malformed', () async {
      await db
          .into(db.savedItemEntries)
          .insert(
            SavedItemEntriesCompanion.insert(
              kind: 'album',
              itemId: '../x',
              title: 'Bad',
              savedAt: DateTime.utc(2026, 12, 18),
            ),
          );
      await db
          .into(db.savedItemEntries)
          .insert(
            SavedItemEntriesCompanion.insert(
              kind: 'playlist',
              itemId: 'PLGfGJFH5ltY8',
              title: 'Not an album nor an artist',
              savedAt: DateTime.utc(2026, 12, 18),
              artwork: const Value('not a url'),
            ),
          );

      expect(await DriftSavedItems(db).watch().first, isEmpty);
    });
  });
}
