import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';

void main() {
  test('should give a version 14 space room for the listens', () async {
    final db = SpaceDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw.execute('PRAGMA user_version = 14'),
      ),
    );
    addTearDown(db.close);

    expect(await db.select(db.listeningEventEntries).get(), isEmpty);
  });
}
