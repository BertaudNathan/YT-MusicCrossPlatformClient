import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/search/domain/kept_search_results.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/search_result_mapper.dart';

import '../application/search_fakes.dart';

final _at = DateTime.utc(2026, 12, 11, 12);

SearchKey keyOf(
  String text, {
  SearchFilter filter = SearchFilter.all,
  String languageCode = 'fr',
}) => (text: text, filter: filter, languageCode: languageCode);

/// Résultats comparables : les résultats n'ont pas d'égalité de valeur.
List<Map<String, Object?>> described(List<SearchResult>? results) => [
  for (final result in results ?? const <SearchResult>[])
    searchResultToJson(result),
];

/// Comportement commun à toutes les implémentations de [KeptSearchResults].
void keptSearchResultsContract(Future<KeptSearchResults> Function() open) {
  test('should give back what it kept, with the time', () async {
    final kept = await open();

    await kept.keep(keyOf('daft punk'), (results: sampleResults, keptAt: _at));
    final found = await kept.find(keyOf('daft punk'));

    expect(described(found?.results), described(sampleResults));
    expect(found?.keptAt, _at);
  });

  test('should keep each filter and language apart', () async {
    final kept = await open();
    await kept.keep(keyOf('daft punk'), (results: sampleResults, keptAt: _at));

    expect(
      await kept.find(keyOf('daft punk', filter: SearchFilter.songs)),
      isNull,
    );
    expect(await kept.find(keyOf('daft punk', languageCode: 'en')), isNull);
  });

  test('should replace the results of the same search', () async {
    final kept = await open();
    await kept.keep(keyOf('daft punk'), (results: sampleResults, keptAt: _at));
    final later = _at.add(const Duration(minutes: 1));

    await kept.keep(keyOf('daft punk'), (
      results: sampleResults.take(1).toList(),
      keptAt: later,
    ));
    final found = await kept.find(keyOf('daft punk'));

    expect(found?.results, hasLength(1));
    expect(found?.keptAt, later);
  });

  test('should forget every filter and language of a search', () async {
    final kept = await open();
    await kept.keep(keyOf('daft punk'), (results: sampleResults, keptAt: _at));
    await kept.keep(
      keyOf('daft punk', filter: SearchFilter.songs, languageCode: 'en'),
      (results: sampleResults, keptAt: _at),
    );
    await kept.keep(keyOf('stromae'), (results: sampleResults, keptAt: _at));

    await kept.forget('daft punk');

    expect(await kept.find(keyOf('daft punk')), isNull);
    expect(
      await kept.find(
        keyOf('daft punk', filter: SearchFilter.songs, languageCode: 'en'),
      ),
      isNull,
    );
    expect(await kept.find(keyOf('stromae')), isNotNull);
  });

  test('should drop what was kept up to a time', () async {
    final kept = await open();
    final later = _at.add(const Duration(minutes: 5));
    await kept.keep(keyOf('daft punk'), (results: sampleResults, keptAt: _at));
    await kept.keep(keyOf('stromae'), (results: sampleResults, keptAt: later));

    await kept.dropKeptUntil(_at);

    expect(await kept.find(keyOf('daft punk')), isNull);
    expect(await kept.find(keyOf('stromae')), isNotNull);
  });

  test('should forget everything', () async {
    final kept = await open();
    await kept.keep(keyOf('stromae'), (results: sampleResults, keptAt: _at));

    await kept.clear();

    expect(await kept.find(keyOf('stromae')), isNull);
  });
}
