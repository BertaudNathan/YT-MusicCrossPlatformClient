import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/drift_outbox.dart';

import 'outbox_contract.dart';

SpaceDatabase _open() {
  final db = SpaceDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

void main() {
  group('DriftOutbox', () {
    outboxContract(() async => DriftOutbox(_open()));

    test('should find the changes again in the same space', () async {
      final db = _open();
      await DriftOutbox(db).put(
        operation: 'op',
        target: 'a',
        payload: '1',
        at: DateTime.utc(2026, 12, 15),
      );

      expect(await DriftOutbox(db).pending(), hasLength(1));
    });

    test('should skip a stored change whose dates are unreadable', () async {
      final db = _open();
      await db.customStatement(
        "INSERT INTO pending_changes VALUES ('x', 'op', 'a', '1', 'yesterday', "
        '0, NULL, 0)',
      );

      expect(await DriftOutbox(db).pending(), isEmpty);
    });
  });
}
