import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_search.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_recent_searches.dart';
import 'package:ytmusic_client/features/search/presentation/search_controller.dart';
import 'package:ytmusic_client/features/search/presentation/search_providers.dart';

import '../application/search_fakes.dart';

/// Catalogue qui ne répond qu'à la demande, pour croiser deux recherches.
final class _SlowCatalog implements CatalogSearch {
  final pending = <Completer<Result<List<SearchResult>, SearchFailure>>>[];

  @override
  Future<Result<List<SearchResult>, SearchFailure>> search(
    SearchQuery query,
    SearchFilter filter, {
    required String languageCode,
  }) {
    final answer = Completer<Result<List<SearchResult>, SearchFailure>>();
    pending.add(answer);
    return answer.future;
  }
}

final class _Harness {
  new({CatalogSearch? catalog}) : catalog = catalog ?? FakeCatalogSearch() {
    container = ProviderContainer(
      overrides: [
        catalogSearchProvider.overrideWithValue(this.catalog),
        recentSearchesProvider.overrideWithValue(recent),
        searchDebounceProvider.overrideWithValue(Duration.zero),
      ],
    );
    addTearDown(container.dispose);
    container.listen(searchControllerProvider, (_, _) {});
  }

  final CatalogSearch catalog;
  final recent = MemoryRecentSearches();
  late final ProviderContainer container;

  SearchController get controller =>
      container.read(searchControllerProvider.notifier);

  SearchState get state => container.read(searchControllerProvider);
}

void main() {
  test('should start without a search', () {
    final harness = _Harness();

    expect(harness.state.status, isA<SearchIdle>());
    expect(harness.state.filter, SearchFilter.all);
  });

  test('should show the results of a search', () async {
    final harness = _Harness();

    await harness.controller.submit(' daft punk ', languageCode: 'fr');

    expect(harness.state.query, queryOf('daft punk'));
    expect(
      harness.state.status,
      isA<SearchLoaded>().having((s) => s.results, 'results', sampleResults),
    );
    expect((harness.catalog as FakeCatalogSearch).searches, [
      ('daft punk', SearchFilter.all, 'fr'),
    ]);
  });

  test('should remember a submitted search', () async {
    final harness = _Harness();

    await harness.controller.submit('daft punk', languageCode: 'en');

    expect((await harness.recent.watch().first).map((q) => q.text), [
      'daft punk',
    ]);
  });

  test('should search while typing, after a pause', () async {
    final harness = _Harness();

    harness.controller
      ..type('d', languageCode: 'fr')
      ..type('da', languageCode: 'fr')
      ..type('daft', languageCode: 'fr');
    await pumpEventQueue();

    expect((harness.catalog as FakeCatalogSearch).searches, [
      ('daft', SearchFilter.all, 'fr'),
    ]);
    expect(harness.state.status, isA<SearchLoaded>());
  });

  test('should not remember what is only typed', () async {
    final harness = _Harness();

    harness.controller.type('daft', languageCode: 'en');
    await pumpEventQueue();

    expect(await harness.recent.watch().first, isEmpty);
  });

  test('should go back to recent searches when the text is erased', () async {
    final harness = _Harness();
    await harness.controller.submit('daft punk', languageCode: 'en');

    harness.controller.type('  ', languageCode: 'en');
    await pumpEventQueue();

    expect(harness.state.status, isA<SearchIdle>());
  });

  test('should drop a pending search when the text is erased', () async {
    final harness = _Harness();

    harness.controller
      ..type('daft', languageCode: 'en')
      ..type('', languageCode: 'en');
    await pumpEventQueue();

    expect((harness.catalog as FakeCatalogSearch).searches, isEmpty);
    expect(harness.state.status, isA<SearchIdle>());
  });

  test('should apply a filter to the text being typed', () async {
    final harness = _Harness();
    harness.controller.type('daft', languageCode: 'en');

    await harness.controller.choose(SearchFilter.songs, languageCode: 'en');
    await pumpEventQueue();

    expect((harness.catalog as FakeCatalogSearch).searches, [
      ('daft', SearchFilter.songs, 'en'),
    ]);
  });

  test('should ignore a blank search', () async {
    final harness = _Harness();

    await harness.controller.submit('   ', languageCode: 'en');

    expect(harness.state.status, isA<SearchIdle>());
    expect((harness.catalog as FakeCatalogSearch).searches, isEmpty);
  });

  test('should show the failure of a search', () async {
    final harness = _Harness(
      catalog: FakeCatalogSearch(const Err(SearchFailure.offline)),
    );

    await harness.controller.submit('daft punk', languageCode: 'en');

    expect(
      harness.state.status,
      isA<SearchFailed>().having(
        (s) => s.failure,
        'failure',
        SearchFailure.offline,
      ),
    );
  });

  test('should search again when the filter changes', () async {
    final harness = _Harness();
    await harness.controller.submit('daft punk', languageCode: 'en');

    await harness.controller.choose(SearchFilter.albums, languageCode: 'en');

    expect(harness.state.filter, SearchFilter.albums);
    expect((harness.catalog as FakeCatalogSearch).searches.last, (
      'daft punk',
      SearchFilter.albums,
      'en',
    ));
  });

  test('should only remember the filter before any search', () async {
    final harness = _Harness();

    await harness.controller.choose(SearchFilter.artists, languageCode: 'en');

    expect(harness.state.filter, SearchFilter.artists);
    expect((harness.catalog as FakeCatalogSearch).searches, isEmpty);
  });

  test('should retry the last search', () async {
    final harness = _Harness(
      catalog: FakeCatalogSearch(const Err(SearchFailure.unavailable)),
    );
    await harness.controller.submit('daft punk', languageCode: 'en');
    (harness.catalog as FakeCatalogSearch).outcome = Success(sampleResults);

    await harness.controller.retry(languageCode: 'en');

    expect(harness.state.status, isA<SearchLoaded>());
  });

  test('should keep only the answer of the latest search', () async {
    final catalog = _SlowCatalog();
    final harness = _Harness(catalog: catalog);
    final first = harness.controller.submit('daft', languageCode: 'en');
    await pumpEventQueue();
    final second = harness.controller.submit('stromae', languageCode: 'en');
    await pumpEventQueue();

    catalog.pending[1].complete(Success([sampleResults.first]));
    catalog.pending[0].complete(Success(sampleResults));
    await Future.wait([first, second]);

    expect(harness.state.query, queryOf('stromae'));
    expect((harness.state.status as SearchLoaded).results, [
      sampleResults.first,
    ]);
  });

  test('should show the loading state while searching', () async {
    final catalog = _SlowCatalog();
    final harness = _Harness(catalog: catalog);

    unawaited(harness.controller.submit('daft', languageCode: 'en'));
    await pumpEventQueue();

    expect(harness.state.status, isA<SearchLoading>());
    catalog.pending.single.complete(const Success([]));
  });

  test('should forget recent searches', () async {
    final harness = _Harness();
    await harness.recent.remember(queryOf('daft punk'));
    await harness.recent.remember(queryOf('stromae'));

    await harness.controller.forget(queryOf('stromae'));
    expect((await harness.recent.watch().first).map((q) => q.text), [
      'daft punk',
    ]);

    await harness.controller.clearRecent();
    expect(await harness.recent.watch().first, isEmpty);
  });
}
