import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';

import 'catalog_page_harness.dart';
import 'search_page_harness.dart' show expectAccessible;

const _album = '/albums/MPREb_K8qWMWVqXGi';

void main() {
  group('AlbumPage', () {
    testWidgets('should show the album and its numbered tracks', (
      tester,
    ) async {
      final page = CatalogPageHarness();

      await page.pump(tester, _album, locale: const Locale('fr'));

      expect(find.text('Random Access Memories'), findsWidgets);
      expect(find.text('Give Life Back to Music'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('2013'), findsOneWidget);
      expect(page.pages.opened.single.$2, 'fr');
    });

    testWidgets('should play the whole album from the first track', (
      tester,
    ) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _album);

      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      final queue = page.playerOf(tester).queue;
      expect(queue?.tracks.map((t) => t.title), [
        'Give Life Back to Music',
        'Get Lucky',
      ]);
      expect(queue?.index, 0);
    });

    testWidgets('should play the album from the tapped track', (tester) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _album);

      await tester.tap(find.text('Get Lucky'));
      await tester.pumpAndSettle();

      expect(page.playerOf(tester).queue?.index, 1);
    });

    testWidgets('should open the artist of the album', (tester) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _album);

      await tester.tap(find.bySemanticsLabel("Open Daft Punk's page"));
      await tester.pumpAndSettle();

      expect(page.path, '/artists/UCRr1xG_2WIDs18a6cIiCxeA');
      expect(find.text('Top songs'), findsOneWidget);
    });

    testWidgets('should open the artist from the menu of a track', (
      tester,
    ) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _album);

      await tester.tap(find.byTooltip('More actions for Get Lucky'));
      await tester.pumpAndSettle();
      expect(find.text('Go to album'), findsNothing, reason: 'already there');
      await tester.tap(find.text('Go to artist'));
      await tester.pumpAndSettle();

      expect(page.path, '/artists/UCRr1xG_2WIDs18a6cIiCxeA');
    });

    testWidgets('should not repeat the album on its tracks', (tester) async {
      await CatalogPageHarness().pump(tester, _album);

      expect(
        find.text('Song · Daft Punk · 4:36', findRichText: true),
        findsNWidgets(2),
      );
    });

    testWidgets('should say when the album no longer exists', (tester) async {
      final page = CatalogPageHarness();
      page.pages.failure = SearchFailure.notFound;

      await page.pump(tester, _album);

      expect(
        find.text('This page no longer exists on YouTube Music.'),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('should say an unknown address leads nowhere', (tester) async {
      final page = CatalogPageHarness();

      await page.pump(tester, '/albums/not-an-album');

      expect(
        find.text('This page no longer exists on YouTube Music.'),
        findsOneWidget,
      );
      expect(page.pages.opened, isEmpty);
    });

    testWidgets('should retry once back online', (tester) async {
      final page = CatalogPageHarness();
      page.pages.failure = SearchFailure.offline;
      await page.pump(tester, _album);
      expect(find.textContaining("You're offline"), findsOneWidget);

      page.pages.failure = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Get Lucky'), findsOneWidget);
    });

    testWidgets('should announce the loading', (tester) async {
      final page = CatalogPageHarness();
      page.pages.hold = Completer();

      await page.pump(tester, _album, settle: false);
      await tester.pump();

      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      page.pages.hold?.complete();
      await tester.pumpAndSettle();
    });

    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('should be accessible in the $name theme', (tester) async {
        final page = CatalogPageHarness();
        await page.pump(tester, _album, theme: theme);

        await expectAccessible(tester);
      });
    }
  });
}
