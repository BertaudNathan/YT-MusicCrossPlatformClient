import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/application/suggest_searches.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_suggestion.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_recent_searches.dart';

import 'search_fakes.dart';

Future<List<(String, bool)>> _suggest(
  FakeCatalogSearch catalog,
  MemoryRecentSearches recent,
  String text,
) async {
  final suggestions = await SuggestSearches(catalog)(
    queryOf(text),
    recent: await recent.watch().first,
    languageCode: 'fr',
  );
  return [for (final s in suggestions) (s.query.text, s.recent)];
}

void main() {
  late FakeCatalogSearch catalog;
  late MemoryRecentSearches recent;

  setUp(() async {
    catalog = FakeCatalogSearch();
    recent = MemoryRecentSearches();
    await recent.remember(queryOf('stromae'));
    await recent.remember(queryOf('Daft Punk Get Lucky'));
  });

  test(
    'should put matching recent searches before those of YouTube Music',
    () async {
      expect(await _suggest(catalog, recent, 'daft'), [
        ('Daft Punk Get Lucky', true),
        ('daft punk', false),
      ]);
      expect(catalog.suggested, [('daft', 'fr')]);
    },
  );

  test('should not suggest the text already typed', () async {
    expect(await _suggest(catalog, recent, 'Daft Punk'), [
      ('Daft Punk Get Lucky', true),
    ]);
  });

  test('should keep suggesting recent searches without network', () async {
    catalog.suggestions = const Err(SearchFailure.offline);

    expect(await _suggest(catalog, recent, 'st'), [('stromae', true)]);
  });

  test('should keep ten suggestions at most', () async {
    catalog.suggestions = Success([
      for (var n = 0; n < 15; n++) queryOf('daft $n'),
    ]);

    final suggestions = await _suggest(catalog, recent, 'daft');

    expect(suggestions, hasLength(SearchSuggestion.max));
    expect(suggestions.first, ('Daft Punk Get Lucky', true));
  });
}
