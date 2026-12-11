import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/application/clear_recent_searches.dart';
import 'package:ytmusic_client/features/search/application/forget_recent_search.dart';
import 'package:ytmusic_client/features/search/application/search_catalog.dart';
import 'package:ytmusic_client/features/search/application/search_result_cache.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_kept_search_results.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_recent_searches.dart';

import '../infrastructure/kept_search_results_contract.dart' show keyOf;

import 'search_fakes.dart';

final class _Clock implements Clock {
  DateTime time = DateTime.utc(2026, 12, 10, 12);

  @override
  DateTime now() => time;
}

void main() {
  late _Clock clock;
  late MemoryKeptSearchResults stored;
  late SearchResultCache cache;

  setUp(() {
    clock = _Clock();
    stored = MemoryKeptSearchResults();
    cache = SearchResultCache(stored, clock);
  });

  group('SearchResultCache', () {
    Future<List<SearchResult>?> find(String text, [String language = 'fr']) =>
        cache.find(queryOf(text), SearchFilter.all, language);

    Future<void> keep(String text, [SearchFilter filter = SearchFilter.all]) =>
        cache.keep(queryOf(text), filter, 'fr', sampleResults);

    test('should give back results kept less than 30 minutes ago', () async {
      await keep('Daft Punk');
      clock.time = clock.time.add(const Duration(minutes: 29));

      expect(await find('daft punk'), sampleResults);
    });

    test('should drop results after 30 minutes', () async {
      await keep('daft punk');
      clock.time = clock.time.add(const Duration(minutes: 30));

      expect(await find('daft punk'), isNull);
    });

    test('should erase stale results from the storage', () async {
      await keep('daft punk');
      clock.time = clock.time.add(const Duration(minutes: 31));

      await cache.forgetStale();

      expect(await stored.find(keyOf('daft punk')), isNull);
    });

    test('should keep each filter and language apart', () async {
      await keep('daft punk');

      expect(
        await cache.find(queryOf('daft punk'), SearchFilter.songs, 'fr'),
        isNull,
      );
      expect(await find('daft punk', 'en'), isNull);
    });

    test('should forget every filter of a query', () async {
      await keep('daft punk');
      await keep('daft punk', SearchFilter.songs);
      await keep('stromae');

      await cache.forget(queryOf('DAFT PUNK'));

      expect(await find('daft punk'), isNull);
      expect(
        await cache.find(queryOf('daft punk'), SearchFilter.songs, 'fr'),
        isNull,
      );
      expect(await find('stromae'), sampleResults);
    });

    test('should forget everything', () async {
      await keep('stromae');

      await cache.clear();

      expect(await find('stromae'), isNull);
    });
  });

  group('SearchCatalog with the cache', () {
    late FakeCatalogSearch catalog;
    late SearchCatalog search;

    setUp(() {
      catalog = FakeCatalogSearch();
      search = SearchCatalog(catalog, cache);
    });

    test('should answer a kept search without the network', () async {
      await search(
        queryOf('daft punk'),
        SearchFilter.all,
        languageCode: 'fr',
        keep: true,
      );

      final outcome = await search(
        queryOf('daft punk'),
        SearchFilter.all,
        languageCode: 'fr',
      );

      expect(catalog.searches, hasLength(1));
      expect(outcome, isA<Success<List<SearchResult>, SearchFailure>>());
    });

    test('should not keep a search that is only typed', () async {
      for (var i = 0; i < 2; i++) {
        await search(queryOf('daft'), SearchFilter.all, languageCode: 'fr');
      }

      expect(catalog.searches, hasLength(2));
    });

    test('should not keep a failure', () async {
      catalog.outcome = const Err(SearchFailure.offline);
      await search(
        queryOf('daft punk'),
        SearchFilter.all,
        languageCode: 'fr',
        keep: true,
      );
      catalog.outcome = null;

      await search(queryOf('daft punk'), SearchFilter.all, languageCode: 'fr');

      expect(catalog.searches, hasLength(2));
    });

    test('should ask again once the kept results are stale', () async {
      await search(
        queryOf('daft punk'),
        SearchFilter.all,
        languageCode: 'fr',
        keep: true,
      );
      clock.time = clock.time.add(const Duration(minutes: 31));

      await search(queryOf('daft punk'), SearchFilter.all, languageCode: 'fr');

      expect(catalog.searches, hasLength(2));
    });
  });

  group('Erasing recent searches', () {
    test('should drop the kept results of a forgotten search', () async {
      await cache.keep(
        queryOf('stromae'),
        SearchFilter.all,
        'fr',
        sampleResults,
      );

      await ForgetRecentSearch(MemoryRecentSearches(), cache)(
        queryOf('stromae'),
      );

      expect(
        await cache.find(queryOf('stromae'), SearchFilter.all, 'fr'),
        isNull,
      );
    });

    test('should drop every kept result when clearing', () async {
      await cache.keep(
        queryOf('stromae'),
        SearchFilter.all,
        'fr',
        sampleResults,
      );

      await ClearRecentSearches(MemoryRecentSearches(), cache)();

      expect(
        await cache.find(queryOf('stromae'), SearchFilter.all, 'fr'),
        isNull,
      );
    });
  });
}
