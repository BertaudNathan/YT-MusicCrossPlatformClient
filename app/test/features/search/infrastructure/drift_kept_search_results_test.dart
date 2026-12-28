import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/search/infrastructure/drift_kept_search_results.dart';

import '../application/search_fakes.dart';
import 'kept_search_results_contract.dart';

final _at = DateTime.utc(2026, 12, 11, 12);

void main() {
  group('DriftKeptSearchResults', () {
    keptSearchResultsContract(() async {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      return DriftKeptSearchResults(db);
    });

    test('should still have the results once the app is reopened', () async {
      final dir = await Directory.systemTemp.createTemp('kept_results');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/space.sqlite');
      final first = SpaceDatabase(NativeDatabase(file));
      await DriftKeptSearchResults(first)
          .keep(keyOf('daft punk'), (results: sampleResults, keptAt: _at));
      await first.close();

      final reopened = SpaceDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final found = await DriftKeptSearchResults(reopened)
          .find(keyOf('daft punk'));

      expect(described(found?.results), described(sampleResults));
      expect(found?.keptAt, _at);
    });

    test('should skip stored results that are no longer valid', () async {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final kept = DriftKeptSearchResults(db);
      await kept.keep(keyOf('daft punk'), (
        results: sampleResults,
        keptAt: _at,
      ));
      await db.customStatement(
        "UPDATE kept_search_results SET results = '{\"results\": 3}'",
      );

      expect(await kept.find(keyOf('daft punk')), isNull);
    });
  });
}
