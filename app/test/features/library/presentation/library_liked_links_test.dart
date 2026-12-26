import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';

import '../application/library_fakes.dart';
import '../library_samples.dart';
import 'library_page_harness.dart';

FakeLibraryRepository _kept() =>
    FakeLibraryRepository(kept: sampleLibrary, next: Success(sampleLibrary));

Future<void> _openLiked(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(Tab, 'Liked songs'));
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String track, String action) async {
  await tester.tap(find.byTooltip('More actions for $track'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

void main() {
  group('LibraryPage liked song pages', () {
    testWidgets('should open the album of a liked song from its menu', (
      tester,
    ) async {
      final page = LibraryPageHarness(_kept());
      await page.pump(tester);
      await _openLiked(tester);

      await _choose(tester, 'Get Lucky', 'Go to album');

      expect(page.path, '/albums/MPREb_K8qWMWVqXGi');
    });

    testWidgets(
      'should open one of the artists of a liked song from its menu',
      (tester) async {
        final page = LibraryPageHarness(_kept());
        await page.pump(tester);
        await _openLiked(tester);

        await _choose(tester, 'Get Lucky', 'Go to artists');
        await tester.tap(find.text('Pharrell Williams'));
        await tester.pumpAndSettle();

        expect(page.path, '/artists/UCQrGy1Ho1XUYpWpNlOz2xXQ');
      },
    );

    testWidgets('should offer no page YouTube Music does not know', (
      tester,
    ) async {
      await LibraryPageHarness(_kept()).pump(tester);
      await _openLiked(tester);

      await tester.tap(
        find.byTooltip('More actions for Give Life Back to Music'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Go to album'), findsNothing);
      expect(find.text('Go to artist'), findsNothing);
      expect(find.text('Go to artists'), findsNothing);
    });
  });
}
