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

  test('should give a version 15 space room for lyrics', () async {
    final db = SpaceDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw.execute('PRAGMA user_version = 15'),
      ),
    );
    addTearDown(db.close);

    expect(await db.select(db.downloadLyricsEntries).get(), isEmpty);
  });

  test('should keep the downloads of a version 13 space', () async {
    final db = SpaceDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(
            'CREATE TABLE downloads (video_id TEXT NOT NULL PRIMARY KEY, '
            'title TEXT NOT NULL, artists TEXT NOT NULL, album TEXT, '
            'duration_seconds INTEGER, artwork TEXT, status TEXT NOT NULL, '
            'requested_at TEXT NOT NULL)',
          )
          ..execute(
            "INSERT INTO downloads VALUES ('5NV6Rdv1a3I', 'Get Lucky', '[]', "
            "NULL, NULL, NULL, 'done', '2026-12-27T10:00:00.000Z')",
          )
          ..execute('PRAGMA user_version = 13'),
      ),
    );
    addTearDown(db.close);

    final kept = await db.select(db.downloadEntries).getSingle();
    expect((kept.title, kept.playedAt), ('Get Lucky', null));
  });
}
