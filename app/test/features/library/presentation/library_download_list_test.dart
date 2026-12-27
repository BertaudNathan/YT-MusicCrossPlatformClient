import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';

import '../../downloads/download_samples.dart';
import '../../downloads/presentation/download_doubles.dart';
import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../application/library_fakes.dart';
import '../library_samples.dart' show sampleLibrary;
import 'library_page_harness.dart';

Future<LibraryPageHarness> _openDownloads(
  WidgetTester tester,
  DownloadDoubles downloads, {
  Locale locale = const Locale('en'),
  String tab = 'Downloads',
}) async {
  final page = LibraryPageHarness(
    FakeLibraryRepository(kept: sampleLibrary, next: Success(sampleLibrary)),
  );
  await page.pump(tester, downloads: downloads, locale: locale);
  await tester.ensureVisible(find.widgetWithText(Tab, tab));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(Tab, tab));
  await tester.pumpAndSettle();
  return page;
}

DownloadDoubles _two() => DownloadDoubles(
  downloads: [
    downloadOf(giveLife),
    downloadOf(getLucky, status: DownloadStatus.done),
  ],
);

void main() {
  group('Library downloads tab', () {
    testWidgets('should list the downloads and play from the tapped one', (
      tester,
    ) async {
      final page = await _openDownloads(tester, _two());

      expect(find.text('Give Life Back to Music'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Downloaded')), findsOneWidget);
      await tester.tap(find.text('Get Lucky'));
      await tester.pumpAndSettle();

      expect(page.playerOf(tester).queue?.index, 1);
      expect(page.playerOf(tester).queue?.tracks, hasLength(2));
    });

    testWidgets('should say how to download when nothing is kept', (
      tester,
    ) async {
      await _openDownloads(tester, DownloadDoubles());

      expect(find.textContaining('No downloads yet'), findsOneWidget);
    });

    testWidgets('should explain why the web keeps nothing', (tester) async {
      await _openDownloads(tester, DownloadDoubles(supported: false));

      expect(
        find.textContaining('Downloads are not available in the browser'),
        findsOneWidget,
      );
    });

    testWidgets('should be accessible in French', (tester) async {
      await _openDownloads(
        tester,
        _two(),
        locale: const Locale('fr'),
        tab: 'Téléchargements',
      );

      await expectAccessible(tester);
    });
  });
}
