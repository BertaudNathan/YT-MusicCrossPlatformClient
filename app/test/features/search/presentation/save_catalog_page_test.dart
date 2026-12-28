import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';

import 'catalog_page_harness.dart';
import 'search_page_harness.dart' show expectAccessible;

const _album = '/albums/MPREb_K8qWMWVqXGi';
const _artist = '/artists/UCRr1xG_2WIDs18a6cIiCxeA';
const _save = 'Save to library';

/// Action de page [label], en texte ou en pictogramme selon la largeur.
Finder _action(String label) => find.byWidgetPredicate(
  (widget) => widget is AdaptiveActionButton && widget.label == label,
);

Future<void> _toggle(WidgetTester tester, {String label = _save}) async {
  await tester.tap(_action(label));
  await tester.pumpAndSettle();
}

void main() {
  group('Save to library', () {
    testWidgets('should save the album with its artists and cover', (
      tester,
    ) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _album);

      await _toggle(tester);

      final [album] = await page.savedItems(tester);
      expect(album.id.value, 'MPREb_K8qWMWVqXGi');
      expect(album.title, 'Random Access Memories');
      expect(album.subtitle, 'Daft Punk');
      expect(album.artwork, isNotNull);
    });

    testWidgets('should offer to remove the album once saved', (tester) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _album);

      await _toggle(tester);

      expect(_action(_save), findsNothing);
      await _toggle(tester, label: 'Remove from library');
      expect(await page.savedItems(tester), isEmpty);
      expect(_action(_save), findsOneWidget);
    });

    testWidgets('should save the artist', (tester) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _artist);

      await _toggle(tester);

      final [artist] = await page.savedItems(tester);
      expect(artist.id.value, 'UCRr1xG_2WIDs18a6cIiCxeA');
      expect(artist.title, 'Daft Punk');
      expect(artist.subtitle, isNull);
    });

    testWidgets('should stay accessible once saved, in French too', (
      tester,
    ) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _artist, locale: const Locale('fr'));

      final handle = tester.ensureSemantics();
      await _toggle(tester, label: 'Enregistrer dans la bibliothèque');

      await expectAccessible(tester);
      handle.dispose();
    });

    testWidgets('should show only its pictogram on a phone', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final page = CatalogPageHarness();
      await page.pump(tester, _album);

      await tester.tap(find.byTooltip(_save));
      await tester.pumpAndSettle();

      expect(await page.savedItems(tester), hasLength(1));
      expect(find.byTooltip('Remove from library'), findsOneWidget);
    });

    testWidgets('should wait for the account space before saving', (
      tester,
    ) async {
      final page = CatalogPageHarness();
      await page.pump(tester, _album, spaceOpen: false);

      final button = tester.widget<AdaptiveActionButton>(_action(_save));
      expect(button.onPressed, isNull, reason: 'it would only be in memory');
      await tester.tap(_action(_save));
      await tester.pumpAndSettle();

      expect(await page.savedItems(tester), isEmpty);
    });
  });
}
