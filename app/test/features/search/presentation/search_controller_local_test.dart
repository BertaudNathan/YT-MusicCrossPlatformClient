import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/search_controller.dart';

import '../application/search_fakes.dart';
import 'search_controller_harness.dart';

SearchHarness _offline({List<SearchResult> local = const []}) => SearchHarness(
  catalog: FakeCatalogSearch(const Err(SearchFailure.offline)),
  local: local,
);

Matcher _local(List<SearchResult> results) => isA<SearchLoaded>()
    .having((s) => s.local, 'local', isTrue)
    .having((s) => s.results, 'results', results);

void main() {
  test('should search the device when the catalog is out of reach', () async {
    final harness = _offline(local: sampleResults);

    await harness.controller.submit('crush', languageCode: 'en');

    expect(harness.state.status, _local([sampleResults[1]]));
  });

  test('should keep the filter when it searches the device', () async {
    final harness = _offline(local: sampleResults);
    await harness.controller.submit('daft', languageCode: 'en');

    await harness.controller.choose(SearchFilter.artists, languageCode: 'en');

    expect(harness.state.status, _local([sampleResults.first]));
  });

  test('should find what was kept meanwhile', () async {
    final harness = _offline();
    await harness.controller.submit('crush', languageCode: 'en');
    expect(harness.state.status, _local(const []));

    harness.keepLocally(sampleResults);
    await pumpEventQueue();

    expect(harness.state.status, _local([sampleResults[1]]));
  });

  test('should search the catalog again once back online', () async {
    final catalog = FakeCatalogSearch(const Err(SearchFailure.offline));
    final harness = SearchHarness(catalog: catalog, local: sampleResults);
    await harness.controller.submit('crush', languageCode: 'en');

    catalog.outcome = Success(sampleResults);
    await harness.controller.retry(languageCode: 'en');

    expect(
      harness.state.status,
      isA<SearchLoaded>().having((s) => s.local, 'local', isFalse),
    );
  });

  test('should search the catalog again when the server answers', () async {
    final catalog = FakeCatalogSearch(const Err(SearchFailure.offline));
    final harness = SearchHarness(catalog: catalog, local: sampleResults);
    await harness.controller.submit('crush', languageCode: 'fr');

    catalog.outcome = Success(sampleResults);
    harness.network.add(ConnectivityStatus.online);
    await pumpEventQueue();

    expect(catalog.searches.last, ('crush', SearchFilter.all, 'fr'));
    expect(
      harness.state.status,
      isA<SearchLoaded>().having((s) => s.local, 'local', isFalse),
    );
  });

  test('should leave catalog results alone when the server answers', () async {
    final harness = SearchHarness();
    await harness.controller.submit('daft punk', languageCode: 'en');

    harness.network.add(ConnectivityStatus.online);
    await pumpEventQueue();

    expect((harness.catalog as FakeCatalogSearch).searches, hasLength(1));
  });

  test('should not tell catalog results apart from before', () async {
    final harness = SearchHarness(local: sampleResults);

    await harness.controller.submit('daft punk', languageCode: 'en');
    harness.keepLocally(const []);
    await pumpEventQueue();

    expect(
      harness.state.status,
      isA<SearchLoaded>()
          .having((s) => s.local, 'local', isFalse)
          .having((s) => s.results, 'results', sampleResults),
    );
  });
}
