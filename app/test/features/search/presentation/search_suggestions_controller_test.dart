import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_recent_searches.dart';
import 'package:ytmusic_client/features/search/presentation/search_providers.dart';
import 'package:ytmusic_client/features/search/presentation/search_suggestions_controller.dart';

import '../application/search_fakes.dart';

final class _Suggestions {
  new() {
    container = ProviderContainer(
      overrides: [
        catalogSearchProvider.overrideWithValue(catalog),
        recentSearchesProvider.overrideWithValue(MemoryRecentSearches()),
        searchDebounceProvider.overrideWithValue(Duration.zero),
      ],
    );
    addTearDown(container.dispose);
    container.listen(searchSuggestionsProvider, (_, _) {});
  }

  final catalog = FakeCatalogSearch();
  late final ProviderContainer container;

  SearchSuggestionsController get controller =>
      container.read(searchSuggestionsProvider.notifier);

  List<String> get shown => [
    for (final s in container.read(searchSuggestionsProvider)) s.query.text,
  ];
}

void main() {
  test('should suggest searches after a pause in typing', () async {
    final suggestions = _Suggestions()
      ..controller.type('daf', languageCode: 'fr');
    expect(suggestions.shown, isEmpty);

    await pumpEventQueue();

    expect(suggestions.shown, ['daft punk', 'daft punk get lucky']);
    expect(suggestions.catalog.suggested, [('daf', 'fr')]);
  });

  test('should ask once for the last text typed', () async {
    final suggestions = _Suggestions()
      ..controller.type('d', languageCode: 'en')
      ..controller.type('da', languageCode: 'en')
      ..controller.type('daf', languageCode: 'en');

    await pumpEventQueue();

    expect(suggestions.catalog.suggested, [('daf', 'en')]);
  });

  test('should drop the suggestions when the field is emptied', () async {
    final suggestions = _Suggestions()
      ..controller.type('daf', languageCode: 'fr');
    await pumpEventQueue();

    suggestions.controller.type('  ', languageCode: 'fr');
    await pumpEventQueue();

    expect(suggestions.shown, isEmpty);
  });

  test('should drop the suggestions once a search is chosen', () async {
    final suggestions = _Suggestions()
      ..controller.type('daf', languageCode: 'fr');
    await pumpEventQueue();

    suggestions.controller.clear();

    expect(suggestions.shown, isEmpty);
  });

  test('should not show late suggestions for an older text', () async {
    final suggestions = _Suggestions()
      ..controller.type('daf', languageCode: 'fr')
      ..controller.clear();

    await pumpEventQueue();

    expect(suggestions.shown, isEmpty);
  });
}
