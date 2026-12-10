import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_recent_searches.dart';
import 'package:ytmusic_client/features/search/presentation/search_page.dart';
import 'package:ytmusic_client/features/search/presentation/search_providers.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../application/search_fakes.dart';

final class _Page {
  final catalog = FakeCatalogSearch();
  final recent = MemoryRecentSearches();

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogSearchProvider.overrideWithValue(catalog),
          recentSearchesProvider.overrideWithValue(recent),
        ],
        child: MaterialApp(
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SearchPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

Future<void> _search(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

/// Le flux du stockage se lit hors de l'horloge simulée du test.
Future<List<String>?> _recentOf(WidgetTester tester, _Page page) =>
    tester.runAsync(() async {
      final recent = await page.recent.watch().first;
      return [for (final query in recent) query.text];
    });

Future<void> _expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  group('SearchPage before searching', () {
    testWidgets('should explain what can be searched', (tester) async {
      await _Page().pump(tester);

      expect(find.textContaining('Your recent searches stay'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
    });

    testWidgets('should list recent searches, latest first', (tester) async {
      final page = _Page();
      await page.recent.remember(queryOf('daft punk'));
      await page.recent.remember(queryOf('stromae'));

      await page.pump(tester);

      expect(find.text('Recent searches'), findsOneWidget);
      final stromae = tester.getTopLeft(find.text('stromae'));
      expect(
        stromae.dy,
        lessThan(tester.getTopLeft(find.text('daft punk')).dy),
      );
    });

    testWidgets('should search again from a recent search', (tester) async {
      final page = _Page();
      await page.recent.remember(queryOf('stromae'));
      await page.pump(tester);

      await tester.tap(find.text('stromae'));
      await tester.pumpAndSettle();

      expect(page.catalog.searches, [('stromae', SearchFilter.all, 'en')]);
      expect(find.widgetWithText(TextField, 'stromae'), findsOneWidget);
    });

    testWidgets('should forget one recent search', (tester) async {
      final page = _Page();
      await page.recent.remember(queryOf('daft punk'));
      await page.recent.remember(queryOf('stromae'));
      await page.pump(tester);

      await tester.tap(find.byTooltip('Remove “stromae” from recent searches'));
      await tester.pumpAndSettle();

      expect(find.text('stromae'), findsNothing);
      expect(find.text('daft punk'), findsOneWidget);
    });

    testWidgets('should clear every recent search', (tester) async {
      final page = _Page();
      await page.recent.remember(queryOf('daft punk'));
      await page.pump(tester);

      await tester.tap(find.text('Clear all'));
      await tester.pumpAndSettle();

      expect(find.text('daft punk'), findsNothing);
      expect(find.textContaining('Your recent searches stay'), findsOneWidget);
    });
  });

  group('SearchPage results', () {
    testWidgets('should show and announce the number of results', (
      tester,
    ) async {
      await _Page().pump(tester);

      await _search(tester, 'daft punk');

      expect(find.text('5 results'), findsOneWidget);
      expect(find.text('Instant Crush'), findsOneWidget);
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        contains('5 results'),
      );
    });

    testWidgets('should show results while typing, without remembering', (
      tester,
    ) async {
      final page = _Page();
      await page.pump(tester);

      await tester.enterText(find.byType(TextField), 'daft');
      await tester.pump(const Duration(milliseconds: 99));
      expect(page.catalog.searches, isEmpty);
      await tester.pumpAndSettle();

      expect(page.catalog.searches, [('daft', SearchFilter.all, 'en')]);
      expect(find.text('5 results'), findsOneWidget);
      expect(await _recentOf(tester, page), isEmpty);
    });

    testWidgets('should remember a search once submitted', (tester) async {
      final page = _Page();
      await page.pump(tester);

      await _search(tester, 'daft punk');

      expect(await _recentOf(tester, page), ['daft punk']);
    });

    testWidgets('should describe each kind of result', (tester) async {
      final handle = tester.ensureSemantics();
      await _Page().pump(tester);

      await _search(tester, 'daft punk');

      expect(find.text('Artist'), findsOneWidget);
      expect(
        find.text('Song · Daft Punk, Julian Casablancas · 5:38'),
        findsOneWidget,
      );
      expect(find.text('Video'), findsOneWidget);
      final explicit = find.ancestor(
        of: find.byIcon(Icons.explicit),
        matching: find.byType(ListTile),
      );
      expect(tester.getSemantics(explicit).label, contains('Explicit'));
      expect(find.text('Album · Daft Punk · 2013'), findsOneWidget);
      expect(find.text('Playlist · Léa'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('should search again with the chosen filter', (tester) async {
      final page = _Page();
      await page.pump(tester);
      await _search(tester, 'daft punk');

      await tester.tap(find.text('Albums'));
      await tester.pumpAndSettle();

      expect(page.catalog.searches.last, (
        'daft punk',
        SearchFilter.albums,
        'en',
      ));
    });

    testWidgets('should say when nothing is found', (tester) async {
      final page = _Page()..catalog.outcome = const Success([]);
      await page.pump(tester);

      await _search(tester, 'zzzz');

      expect(find.text('No results'), findsOneWidget);
      expect(find.textContaining('Check the spelling'), findsOneWidget);
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        contains('No results'),
      );
    });

    testWidgets('should empty the field with its clear button', (tester) async {
      await _Page().pump(tester);
      await tester.enterText(find.byType(TextField), 'daft');
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Clear the text'));
      await tester.pumpAndSettle();

      expect(find.text('daft'), findsNothing);
      expect(find.textContaining('Your recent searches stay'), findsOneWidget);
    });
  });

  group('SearchPage failures', () {
    for (final (failure, message) in [
      (SearchFailure.offline, "You're offline."),
      (SearchFailure.unavailable, "YouTube Music isn't responding."),
      (SearchFailure.signedOut, 'Your session has ended.'),
      (SearchFailure.unexpected, "The search didn't work."),
    ]) {
      testWidgets('should explain ${failure.code}', (tester) async {
        final page = _Page()..catalog.outcome = Err(failure);
        await page.pump(tester);

        await _search(tester, 'daft punk');

        expect(find.textContaining(message), findsOneWidget);
      });
    }

    testWidgets('should search again from the failure', (tester) async {
      final page = _Page()..catalog.outcome = const Err(SearchFailure.offline);
      await page.pump(tester);
      await _search(tester, 'daft punk');
      page.catalog.outcome = null;

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('5 results'), findsOneWidget);
    });
  });

  group('SearchPage languages and accessibility', () {
    testWidgets('should speak French to a French reader', (tester) async {
      final page = _Page();
      await page.pump(tester, locale: const Locale('fr'));

      await _search(tester, 'daft punk');

      expect(find.text('Rechercher'), findsOneWidget);
      expect(find.text('5 résultats'), findsOneWidget);
      expect(find.text('Titres'), findsOneWidget);
      expect(page.catalog.searches.single.$3, 'fr');
    });

    for (final (label, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('should meet accessibility guidelines ($label)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final page = _Page();
        await page.recent.remember(queryOf('stromae'));
        await page.pump(tester, theme: theme);
        await _expectAccessible(tester);

        await _search(tester, 'daft punk');
        await _expectAccessible(tester);
        handle.dispose();
      });
    }
  });
}
