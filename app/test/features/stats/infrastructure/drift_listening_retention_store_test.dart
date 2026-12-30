import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/stats/domain/listening_retention.dart';
import 'package:ytmusic_client/features/stats/infrastructure/drift_listening_retention_store.dart';

void main() {
  group('DriftListeningRetentionStore', () {
    late SpaceDatabase db;
    late DriftListeningRetentionStore store;

    setUp(() {
      db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      store = DriftListeningRetentionStore(db);
    });

    test('should start with the default duration', () async {
      expect(await store.load(), ListeningRetention.standard);
    });

    for (final retention in ListeningRetention.values) {
      test('should give back ${retention.name}', () async {
        await store.save(retention);

        expect(await store.load(), retention);
      });
    }

    test('should ignore a duration it does not know', () async {
      await db.saveSetting('listening_retention_years', '-3');

      expect(await store.load(), ListeningRetention.standard);
    });
  });
}
