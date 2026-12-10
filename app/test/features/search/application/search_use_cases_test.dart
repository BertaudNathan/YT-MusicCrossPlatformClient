import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/application/clear_recent_searches.dart';
import 'package:ytmusic_client/features/search/application/forget_recent_search.dart';
import 'package:ytmusic_client/features/search/application/remember_search.dart';
import 'package:ytmusic_client/features/search/application/search_catalog.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_recent_searches.dart';

import 'search_fakes.dart';

Future<List<String>> _recent(MemoryRecentSearches recent) async =>
    (await recent.watch().first).map((q) => q.text).toList();

void main() {
  group('SearchCatalog', () {
    test('should search without remembering the query', () async {
      final catalog = FakeCatalogSearch();

      final outcome = await SearchCatalog(catalog)(
        queryOf('daft punk'),
        SearchFilter.songs,
        languageCode: 'fr',
      );

      expect(outcome, isA<Success<List<SearchResult>, SearchFailure>>());
      expect(catalog.searches, [('daft punk', SearchFilter.songs, 'fr')]);
    });
  });

  group('Recent searches', () {
    test('should remember a search', () async {
      final recent = MemoryRecentSearches();

      await RememberSearch(recent)(queryOf('stromae'));

      expect(await _recent(recent), ['stromae']);
    });

    test('should forget one search', () async {
      final recent = MemoryRecentSearches();
      await recent.remember(queryOf('daft punk'));
      await recent.remember(queryOf('stromae'));

      await ForgetRecentSearch(recent)(queryOf('daft punk'));

      expect(await _recent(recent), ['stromae']);
    });

    test('should forget every search', () async {
      final recent = MemoryRecentSearches();
      await recent.remember(queryOf('daft punk'));

      await ClearRecentSearches(recent)();

      expect(await _recent(recent), isEmpty);
    });
  });
}
