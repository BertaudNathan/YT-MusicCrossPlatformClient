import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';

import '../application/search_fakes.dart';

import 'search_page_harness.dart';

void main() {
  group('SearchPage results', () {
    testWidgets('should show and announce the number of results', (
      tester,
    ) async {
      await SearchPageHarness().pump(tester);

      await searchFor(tester, 'daft punk');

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
      final page = SearchPageHarness();
      await page.pump(tester);

      await tester.enterText(find.byType(TextField), 'daft');
      await tester.pump(const Duration(milliseconds: 99));
      expect(page.catalog.searches, isEmpty);
      await tester.pumpAndSettle();

      expect(page.catalog.searches, [('daft', SearchFilter.all, 'en')]);
      expect(find.text('5 results'), findsOneWidget);
      expect(await recentOf(tester, page), isEmpty);
    });

    testWidgets('should remember a search once submitted', (tester) async {
      final page = SearchPageHarness();
      await page.pump(tester);

      await searchFor(tester, 'daft punk');

      expect(await recentOf(tester, page), ['daft punk']);
    });

    testWidgets('should keep the last results while the next one loads', (
      tester,
    ) async {
      final page = SearchPageHarness();
      await page.pump(tester);
      await searchFor(tester, 'daft');
      page.catalog.hold = Completer();

      await tester.enterText(find.byType(TextField), 'daft punk');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();

      expect(find.text('Instant Crush'), findsOneWidget);
      expect(find.bySemanticsLabel('Searching'), findsOneWidget);
      page.catalog.hold?.complete();
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('should reopen a recent search without the network', (
      tester,
    ) async {
      final page = SearchPageHarness();
      await page.pump(tester);
      await searchFor(tester, 'daft punk');
      await tester.tap(find.byTooltip('Clear the text'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('daft punk'));
      await tester.pumpAndSettle();

      expect(page.catalog.searches, hasLength(1));
      expect(find.text('5 results'), findsOneWidget);
    });

    testWidgets('should play the songs and videos from the one tapped', (
      tester,
    ) async {
      final page = SearchPageHarness();
      await page.pump(tester);
      await searchFor(tester, 'daft punk');

      await tester.tap(find.text('Instant Crush'));
      await tester.pumpAndSettle();

      final queue = page.player.resolver.asked;
      expect(queue, hasLength(1));
      final state = page.container(tester).read(playerControllerProvider);
      expect(state.queue?.tracks.map((t) => t.title), [
        'Instant Crush',
        'Digital Love',
      ]);
      expect(state.track?.title, 'Instant Crush');
      expect(state.track?.artists.map((a) => a.name), [
        'Daft Punk',
        'Julian Casablancas',
      ]);
    });

    testWidgets('should not open or play playlists yet', (tester) async {
      final page = SearchPageHarness();
      await page.pump(tester);
      await searchFor(tester, 'daft punk');

      await tester.tap(find.text('Best of Daft Punk'));
      await tester.pumpAndSettle();

      expect(page.player.resolver.asked, isEmpty);
      expect(find.text('Best of Daft Punk'), findsOneWidget);
    });

    testWidgets('should describe each kind of result', (tester) async {
      final handle = tester.ensureSemantics();
      await SearchPageHarness().pump(tester);

      await searchFor(tester, 'daft punk');

      expect(find.text('Artist'), findsOneWidget);
      expect(
        find.text(
          'Song · Daft Punk, Julian Casablancas · '
          'Random Access Memories · 5:38',
          findRichText: true,
        ),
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
      final page = SearchPageHarness();
      await page.pump(tester);
      await searchFor(tester, 'daft punk');

      await tester.tap(find.text('Albums'));
      await tester.pumpAndSettle();

      expect(page.catalog.searches.last, (
        'daft punk',
        SearchFilter.albums,
        'en',
      ));
    });

    testWidgets('should say when nothing is found', (tester) async {
      final page = SearchPageHarness()..catalog.outcome = const Success([]);
      await page.pump(tester);

      await searchFor(tester, 'zzzz');

      expect(find.text('No results'), findsOneWidget);
      expect(find.textContaining('Check the spelling'), findsOneWidget);
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        contains('No results'),
      );
    });

    testWidgets('should empty the field with its clear button', (tester) async {
      await SearchPageHarness().pump(tester);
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
        final page = SearchPageHarness()..catalog.outcome = Err(failure);
        await page.pump(tester);

        await searchFor(tester, 'daft punk');

        expect(find.textContaining(message), findsOneWidget);
      });
    }

    testWidgets('should search again from the failure', (tester) async {
      final page = SearchPageHarness()
        ..catalog.outcome = const Err(SearchFailure.offline);
      await page.pump(tester);
      await searchFor(tester, 'daft punk');
      page.catalog.outcome = null;

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('5 results'), findsOneWidget);
    });
  });

  group('SearchPage languages and accessibility', () {
    testWidgets('should speak French to a French reader', (tester) async {
      final page = SearchPageHarness();
      await page.pump(tester, locale: const Locale('fr'));

      await searchFor(tester, 'daft punk');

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
        final page = SearchPageHarness();
        await page.recent.remember(queryOf('stromae'));
        await page.pump(tester, theme: theme);
        await expectAccessible(tester);

        await searchFor(tester, 'daft punk');
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });
}
