import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/search/infrastructure/drift_recent_searches.dart';

import 'recent_searches_contract.dart';

void main() {
  group('DriftRecentSearches', () {
    recentSearchesContract(() async {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      return DriftRecentSearches(db);
    });

    test('should keep only the text, nothing about when', () async {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final columns = db.recentSearchEntries.$columns.map((c) => c.name);

      expect(columns, unorderedEquals(['position', 'search_text', 'folded']));
    });

    test('should skip a stored search that is no longer valid', () async {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.customStatement(
        "INSERT INTO recent_searches (search_text, folded) VALUES ('', '')",
      );
      final searches = DriftRecentSearches(db);
      await searches.remember(query('stromae'));

      final texts = (await searches.watch().first).map((q) => q.text);

      expect(texts, ['stromae']);
    });
  });
}
