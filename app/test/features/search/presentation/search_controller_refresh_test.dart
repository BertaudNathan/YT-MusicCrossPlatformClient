import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/presentation/search_controller.dart';

import '../application/search_fakes.dart';

/// Catalogue qui ne répond qu'à la demande, pour croiser deux recherches.
import 'search_controller_harness.dart';

// Résultats gardés pendant le chargement et cache des recherches récentes.
void main() {
  test('should keep the last results while the next search loads', () async {
    final catalog = SlowCatalog();
    final harness = SearchHarness(catalog: catalog);
    final first = harness.controller.submit('daft', languageCode: 'en');
    await pumpEventQueue();
    catalog.pending.single.complete(Success(sampleResults));
    await first;

    harness.controller.type('daft punk', languageCode: 'en');
    await pumpEventQueue();

    final loading = harness.state.status as SearchLoading;
    expect(loading.previous, sampleResults);
    catalog.pending.last.complete(const Success([]));
  });

  test('should keep the last results through several loads', () async {
    final catalog = SlowCatalog();
    final harness = SearchHarness(catalog: catalog);
    final first = harness.controller.submit('daft', languageCode: 'en');
    await pumpEventQueue();
    catalog.pending.single.complete(Success(sampleResults));
    await first;

    harness.controller
      ..type('daft p', languageCode: 'en')
      ..type('daft pu', languageCode: 'en');
    await pumpEventQueue();
    harness.controller.type('daft pun', languageCode: 'en');
    await pumpEventQueue();

    expect((harness.state.status as SearchLoading).previous, sampleResults);
    for (final answer in catalog.pending.skip(1)) {
      answer.complete(const Success([]));
    }
  });

  test('should load without results when none came before', () async {
    final catalog = SlowCatalog();
    final harness = SearchHarness(catalog: catalog);

    unawaited(harness.controller.submit('daft', languageCode: 'en'));
    await pumpEventQueue();

    expect((harness.state.status as SearchLoading).previous, isNull);
    catalog.pending.single.complete(const Success([]));
  });

  test('should reopen a submitted search from the cache', () async {
    final harness = SearchHarness();
    await harness.controller.submit('daft punk', languageCode: 'en');

    harness.controller.type('Daft Punk', languageCode: 'en');
    await pumpEventQueue();

    expect((harness.catalog as FakeCatalogSearch).searches, hasLength(1));
    expect(harness.state.status, isA<SearchLoaded>());
  });

  test('should keep the filters of a submitted search', () async {
    final harness = SearchHarness();
    await harness.controller.submit('daft punk', languageCode: 'en');
    await harness.controller.choose(SearchFilter.songs, languageCode: 'en');
    await harness.controller.choose(SearchFilter.all, languageCode: 'en');

    await harness.controller.choose(SearchFilter.songs, languageCode: 'en');

    expect((harness.catalog as FakeCatalogSearch).searches, hasLength(2));
  });

  test('should not cache what is only typed', () async {
    final harness = SearchHarness();
    harness.controller.type('daft', languageCode: 'en');
    await pumpEventQueue();
    harness.controller.type('', languageCode: 'en');

    harness.controller.type('daft', languageCode: 'en');
    await pumpEventQueue();

    expect((harness.catalog as FakeCatalogSearch).searches, hasLength(2));
  });
}
