import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';

void main() {
  test('should give a version 12 space room for downloads', () async {
    final db = SpaceDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw.execute('PRAGMA user_version = 12'),
      ),
    );
    addTearDown(db.close);

    expect(await db.select(db.downloadEntries).get(), isEmpty);
    expect(await db.select(db.downloadArtworkEntries).get(), isEmpty);
  });
}
