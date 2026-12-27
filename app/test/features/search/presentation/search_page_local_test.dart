import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/presentation/search_page.dart';

import '../application/search_fakes.dart';
import 'search_page_harness.dart';

SearchPageHarness _offline() => SearchPageHarness()
  ..catalog.outcome = const Err(SearchFailure.offline)
  ..local = sampleResults;

void main() {
  testWidgets('should search the device and say so', (tester) async {
    await _offline().pump(tester);

    await searchFor(tester, 'daft');

    expect(find.text('4 results on this device'), findsOneWidget);
    expect(find.textContaining('your library and downloads'), findsOneWidget);
    expect(find.text('Instant Crush'), findsOneWidget);
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains('4 results on this device'),
    );
  });

  testWidgets('should say the catalogue comes back with the connection', (
    tester,
  ) async {
    await _offline().pump(tester);

    await searchFor(tester, 'nowhere');

    expect(find.text('No results on this device'), findsOneWidget);
    expect(find.textContaining('once you are back online'), findsOneWidget);
  });

  testWidgets('should open a playlist of the library', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SearchPage()),
        GoRoute(
          path: '/playlists/:playlistId',
          builder: (_, state) =>
              Text('playlist ${state.pathParameters['playlistId']}'),
        ),
      ],
    );
    await _offline().pump(tester, router: router);
    await searchFor(tester, 'best of');

    await tester.tap(find.text('Best of Daft Punk'));
    await tester.pumpAndSettle();

    expect(find.text('playlist PLGfGJFH5ltY8'), findsOneWidget);
  });

  testWidgets('should speak French to a French reader', (tester) async {
    await _offline().pump(tester, locale: const Locale('fr'));

    await searchFor(tester, 'daft');

    expect(find.text('4 résultats sur cet appareil'), findsOneWidget);
    expect(find.textContaining('vos téléchargements'), findsOneWidget);
  });

  for (final (label, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should meet accessibility guidelines ($label)', (
      tester,
    ) async {
      await _offline().pump(tester, theme: theme);

      await searchFor(tester, 'daft');

      await expectAccessible(tester);
    });
  }
}
