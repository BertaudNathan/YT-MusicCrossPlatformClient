import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';

void main() {
  group('SpaceDatabase', () {
    test('should accept being closed twice', () async {
      final db = SpaceDatabase(NativeDatabase.memory());
      await db.markOpened(DateTime.utc(2026, 12, 10));

      await Future.wait([db.close(), db.close()]);
      await db.close();
    });

    test('should be new until opened once', () async {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      expect(await db.lastOpenedAt(), isNull);
      await db.markOpened(DateTime.utc(2026, 12, 10, 8));
      expect(await db.lastOpenedAt(), DateTime.utc(2026, 12, 10, 8));
    });
  });
}
