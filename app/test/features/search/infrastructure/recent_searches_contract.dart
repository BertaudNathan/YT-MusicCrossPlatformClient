import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/search/domain/recent_searches.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';

SearchQuery query(String raw) =>
    SearchQuery.create(raw).fold((q) => q, (f) => throw StateError(f.code));

Future<List<String>> _texts(RecentSearches searches) async =>
    (await searches.watch().first).map((q) => q.text).toList();

/// Comportement commun à toutes les implémentations de [RecentSearches].
void recentSearchesContract(Future<RecentSearches> Function() open) {
  test('should start empty', () async {
    expect(await _texts(await open()), isEmpty);
  });

  test('should list the most recent search first', () async {
    final searches = await open();

    await searches.remember(query('daft punk'));
    await searches.remember(query('stromae'));

    expect(await _texts(searches), ['stromae', 'daft punk']);
  });

  test('should move a repeated search to the top, ignoring case', () async {
    final searches = await open();
    await searches.remember(query('Daft Punk'));
    await searches.remember(query('stromae'));

    await searches.remember(query('daft punk'));

    expect(await _texts(searches), ['daft punk', 'stromae']);
  });

  test('should keep only the ${RecentSearches.capacity} latest', () async {
    final searches = await open();

    for (var i = 1; i <= RecentSearches.capacity + 2; i++) {
      await searches.remember(query('search $i'));
    }

    final texts = await _texts(searches);
    expect(texts, hasLength(RecentSearches.capacity));
    expect(texts.first, 'search ${RecentSearches.capacity + 2}');
    expect(texts, isNot(contains('search 2')));
  });

  test('should forget one search, ignoring case', () async {
    final searches = await open();
    await searches.remember(query('Daft Punk'));
    await searches.remember(query('stromae'));

    await searches.forget(query('daft punk'));

    expect(await _texts(searches), ['stromae']);
  });

  test('should forget every search', () async {
    final searches = await open();
    await searches.remember(query('daft punk'));

    await searches.clear();

    expect(await _texts(searches), isEmpty);
  });

  test('should tell watchers about each change', () async {
    final searches = await open();
    final seen = <int>[];
    final watching = searches.watch().listen((l) => seen.add(l.length));
    addTearDown(watching.cancel);
    await _until(() => seen.length == 1);

    await searches.remember(query('daft punk'));
    await _until(() => seen.length == 2);
    await searches.clear();
    await _until(() => seen.length == 3);

    expect(seen, [0, 1, 0]);
  });
}

/// Attend [done] : les flux de la base répondent de façon asynchrone.
Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 500 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
}
