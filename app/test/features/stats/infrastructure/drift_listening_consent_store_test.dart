import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/stats/infrastructure/drift_listening_consent_store.dart';

void main() {
  group('DriftListeningConsentStore', () {
    late SpaceDatabase db;
    late DriftListeningConsentStore store;

    setUp(() {
      db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      store = DriftListeningConsentStore(db);
    });

    test('should know that nothing was chosen yet', () async {
      expect(await store.load(), isNull);
    });

    test('should give back each choice', () async {
      await store.save(allowed: true);
      expect(await store.load(), isTrue);

      await store.save(allowed: false);
      expect(await store.load(), isFalse);
    });

    test('should ask again rather than trust an unreadable choice', () async {
      await db.saveSetting('listening_history', 'maybe');

      expect(await store.load(), isNull);
    });
  });
}
