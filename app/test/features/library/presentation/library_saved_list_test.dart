import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';

import '../application/library_fakes.dart';
import '../library_samples.dart';
import 'library_page_harness.dart';

FakeLibraryRepository _kept() =>
    FakeLibraryRepository(kept: sampleLibrary, next: Success(sampleLibrary));

Future<void> _openTab(WidgetTester tester, String tab) async {
  await tester.tap(find.widgetWithText(Tab, tab));
  await tester.pumpAndSettle();
}

void main() {
  group('LibraryPage saved albums and artists', () {
    testWidgets('should list the saved albums, latest first, and open one', (
      tester,
    ) async {
      final page = LibraryPageHarness(_kept());
      final older = savedAlbum.copyWith(
        savedAt: savedAlbum.savedAt.subtract(const Duration(days: 1)),
      );
      await page.pump(tester, saving: [older]);
      await _openTab(tester, 'Albums');

      expect(find.text('Random Access Memories'), findsOneWidget);
      expect(find.text('Daft Punk'), findsOneWidget);
      await tester.tap(find.text('Random Access Memories'));
      await tester.pumpAndSettle();

      expect(page.path, '/albums/MPREb_bHfHGoy7vuv');
    });

    testWidgets('should list the saved artists and open one', (tester) async {
      final page = LibraryPageHarness(_kept());
      await page.pump(tester, saving: [savedAlbum, savedArtist]);
      await _openTab(tester, 'Artists');

      expect(find.text('Random Access Memories'), findsNothing);
      await tester.tap(find.text('Daft Punk'));
      await tester.pumpAndSettle();

      expect(page.path, '/artists/UC_kRDKYrUlrbtrSiyu5Tflg');
    });

    testWidgets('should remove an album from its menu', (tester) async {
      final page = LibraryPageHarness(_kept());
      await page.pump(tester, saving: [savedAlbum]);
      await _openTab(tester, 'Albums');

      await tester.tap(
        find.byTooltip('More actions for Random Access Memories'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove from library'));
      await tester.pumpAndSettle();

      expect(find.text('Random Access Memories'), findsNothing);
      expect(await tester.runAsync(() => page.saved.watch().first), isEmpty);
    });

    testWidgets('should name the tabs in French', (tester) async {
      await LibraryPageHarness(_kept())
          .pump(tester, locale: const Locale('fr'));

      expect(find.widgetWithText(Tab, 'Artistes'), findsOneWidget);
      expect(find.widgetWithText(Tab, 'Albums'), findsOneWidget);
    });
  });
}
