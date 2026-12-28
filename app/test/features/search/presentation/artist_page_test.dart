import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/search/domain/catalog_pages.dart';

import '../application/catalog_page_fakes.dart';
import 'catalog_page_harness.dart';
import 'search_page_harness.dart' show expectAccessible;

const _artist = '/artists/UCRr1xG_2WIDs18a6cIiCxeA';

void main() {
  group('ArtistPage', () {
    testWidgets('should show the artist, its songs, albums and singles', (
      tester,
    ) async {
      final page = CatalogPageHarness();

      await page.pump(tester, _artist);

      expect(find.text('Daft Punk'), findsWidgets);
      expect(find.text('Instant Crush'), findsOneWidget);
      final order = <double>[];
      for (final title in [
        'Top songs',
        'Albums',
        'Singles and EPs',
        'GLBTM',
        'About',
      ]) {
        await tester.scrollUntilVisible(find.text(title), 100);
        order.add(tester.getTopLeft(find.text(title)).dy);
      }
      final about = find.text(
        'French electronic music duo.',
        findRichText: true,
      );
      expect(about, findsOneWidget);
      expect(tester.getTopLeft(about).dy, greaterThan(order.last));
    });

    testWidgets('should show the photo on the left of the name', (
      tester,
    ) async {
      await CatalogPageHarness().pump(tester, _artist);

      final name = find.descendant(
        of: find.byType(ListView),
        matching: find.text('Daft Punk'),
      );
      final photo = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(ArtworkImage),
      );
      expect(
        tester.getCenter(name.first).dx,
        greaterThan(tester.getCenter(photo.first).dx),
      );
    });

    testWidgets('should fold a long section to its first 4 items', (
      tester,
    ) async {
      final page = CatalogPageHarness();
      page.pages.artistPage = ArtistDetails(
        id: sampleArtistId,
        name: 'Daft Punk',
        albums: albumsNamed(6),
      );
      await page.pump(tester, _artist);

      expect(find.text('Album 4'), findsOneWidget);
      expect(find.text('Album 5'), findsNothing);
      await tester.scrollUntilVisible(find.text('Show all'), 100);
      await tester.tap(find.text('Show all'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Album 6'), 100);
      expect(find.text('Album 6'), findsOneWidget);
      expect(find.text('Show less'), findsOneWidget);
    });

    testWidgets('should open the web links of the description', (tester) async {
      final page = CatalogPageHarness();
      page.pages.artistPage = ArtistDetails(
        id: sampleArtistId,
        name: 'Daft Punk',
        description: 'Official site: https://www.daftpunk.com. Thanks!',
      );
      await page.pump(tester, _artist);

      await tester.tapOnText(
        find.textRange.ofSubstring('https://www.daftpunk.com'),
      );

      expect(page.links, [Uri.parse('https://www.daftpunk.com')]);
    });

    testWidgets('should fold a long description to 4 lines', (tester) async {
      final page = CatalogPageHarness();
      page.pages.artistPage = ArtistDetails(
        id: sampleArtistId,
        name: 'Daft Punk',
        description: List.filled(300, 'robot').join(' '),
      );
      await page.pump(tester, _artist);

      await tester.scrollUntilVisible(find.text('Read more'), 100);
      await tester.tap(find.text('Read more'));
      await tester.pumpAndSettle();

      expect(find.text('Read less'), findsOneWidget);
    });

    testWidgets('should play a top song', (tester) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _artist);

      await tester.tap(find.text('Instant Crush'));
      await tester.pumpAndSettle();

      expect(page.playerOf(tester).queue?.tracks.single.title, 'Instant Crush');
    });

    testWidgets('should open an album of the artist', (tester) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _artist);

      await tester.scrollUntilVisible(find.text('Random Access Memories'), 100);
      await tester.tap(find.text('Random Access Memories'));
      await tester.pumpAndSettle();

      expect(page.path, '/albums/MPREb_K8qWMWVqXGi');
      expect(find.text('Get Lucky'), findsOneWidget);
    });

    testWidgets('should open the album of a top song from its name', (
      tester,
    ) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _artist);

      await tester.tapOnText(find.textRange.ofSubstring('Random Access').first);
      await tester.pumpAndSettle();

      expect(page.path, '/albums/MPREb_K8qWMWVqXGi');
    });

    testWidgets('should be accessible', (tester) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _artist, theme: AppTheme.dark());

      await expectAccessible(tester);
    });

    testWidgets('should keep French labels', (tester) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _artist, locale: const Locale('fr'));

      expect(find.text('Titres populaires'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Singles et EP'), 100);
      expect(find.text('Singles et EP'), findsOneWidget);
    });
  });
}
