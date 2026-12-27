import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_transfers.dart';

import '../../search/presentation/catalog_page_harness.dart';
import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../download_samples.dart';
import 'download_doubles.dart';

const _album = '/albums/MPREb_K8qWMWVqXGi';

Future<void> _pump(
  WidgetTester tester,
  DownloadDoubles downloads, {
  Locale locale = const Locale('en'),
}) => CatalogPageHarness().pump(
  tester,
  _album,
  downloads: downloads,
  locale: locale,
);

Future<void> _choose(WidgetTester tester, String action) async {
  final menu = find.byTooltip('More actions for Get Lucky');
  await tester.ensureVisible(menu);
  await tester.pumpAndSettle();
  await tester.tap(menu);
  await tester.pumpAndSettle();
  await tester.tap(find.text(action).last);
  await tester.pumpAndSettle();
}

void main() {
  group('Track download', () {
    testWidgets('should download a track from its menu', (tester) async {
      final downloads = DownloadDoubles();
      await _pump(tester, downloads);

      await _choose(tester, 'Download');

      expect(downloads.transfers.asked, [getLucky.id]);
      expect(find.text('1 track to download'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Waiting to download')),
        findsOneWidget,
      );
    });

    testWidgets('should show how much of the track is received', (
      tester,
    ) async {
      final downloads = DownloadDoubles(downloads: [downloadOf(getLucky)]);
      await _pump(tester, downloads);

      downloads.transfers.tell(TransferProgress(getLucky.id, 0.42));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(RegExp('Downloading, 42%')), findsOneWidget);
    });

    testWidgets('should cancel a download in progress', (tester) async {
      final downloads = DownloadDoubles(downloads: [downloadOf(getLucky)]);
      await _pump(tester, downloads);

      await _choose(tester, 'Cancel download');

      expect(downloads.store.statusOf(getLucky.id), isNull);
      expect(downloads.transfers.canceled, [getLucky.id]);
    });

    testWidgets('should remove a downloaded track', (tester) async {
      final downloads = DownloadDoubles(
        downloads: [downloadOf(getLucky, status: DownloadStatus.done)],
      );
      await _pump(tester, downloads);
      expect(find.bySemanticsLabel(RegExp('Downloaded')), findsOneWidget);

      await _choose(tester, 'Remove download');

      expect(downloads.store.statusOf(getLucky.id), isNull);
      expect(find.text('1 download removed'), findsOneWidget);
    });

    testWidgets('should name a failed download and offer it again', (
      tester,
    ) async {
      final downloads = DownloadDoubles(
        downloads: [downloadOf(getLucky, status: DownloadStatus.failed)],
      );
      await _pump(tester, downloads);
      expect(find.bySemanticsLabel(RegExp('Download failed')), findsOneWidget);

      await _choose(tester, 'Download');

      expect(downloads.store.statusOf(getLucky.id), DownloadStatus.waiting);
    });

    testWidgets('should refuse to download offline, and say so', (
      tester,
    ) async {
      final downloads = DownloadDoubles(online: false);
      await _pump(tester, downloads);

      await _choose(tester, 'Download');

      expect(downloads.transfers.asked, isEmpty);
      expect(
        find.text('You are offline: downloading needs a connection.'),
        findsOneWidget,
      );
    });

    testWidgets('should explain why the web cannot download', (tester) async {
      await _pump(tester, DownloadDoubles(supported: false));

      await _choose(tester, 'Download');

      expect(
        find.textContaining('Downloads are not available in the browser'),
        findsOneWidget,
      );
    });
  });

  group('DownloadAllButton', () {
    testWidgets('should download the tracks of the album not kept yet', (
      tester,
    ) async {
      final downloads = DownloadDoubles(
        downloads: [downloadOf(getLucky, status: DownloadStatus.done)],
      );
      await _pump(tester, downloads);

      await tester.tap(find.text('Download'));
      await tester.pumpAndSettle();

      expect(downloads.transfers.asked, [giveLife.id]);
      expect(find.text('Cancel download (1/2)'), findsOneWidget);
    });

    testWidgets('should keep the received tracks when canceling the rest', (
      tester,
    ) async {
      final downloads = DownloadDoubles(
        downloads: [
          downloadOf(getLucky, status: DownloadStatus.done),
          downloadOf(giveLife),
        ],
      );
      await _pump(tester, downloads);

      await tester.tap(find.text('Cancel download (1/2)'));
      await tester.pumpAndSettle();

      expect(downloads.store.statusOf(getLucky.id), DownloadStatus.done);
      expect(downloads.store.statusOf(giveLife.id), isNull);
    });

    testWidgets('should remove the album only once confirmed', (tester) async {
      final downloads = DownloadDoubles(
        downloads: [
          for (final track in [getLucky, giveLife])
            downloadOf(track, status: DownloadStatus.done),
        ],
      );
      await _pump(tester, downloads);

      await tester.tap(find.text('Remove downloads'));
      await tester.pumpAndSettle();
      expect(downloads.store.statusOf(getLucky.id), DownloadStatus.done);
      expect(find.textContaining('2 tracks of “Random'), findsOneWidget);
      await tester.tap(find.text('Remove downloads').last);
      await tester.pumpAndSettle();

      expect(downloads.store.statusOf(getLucky.id), isNull);
      expect(downloads.store.statusOf(giveLife.id), isNull);
    });

    testWidgets('should be accessible in every state, in French', (
      tester,
    ) async {
      final downloads = DownloadDoubles(
        downloads: [
          downloadOf(getLucky, status: DownloadStatus.done),
          downloadOf(giveLife),
        ],
      );
      await _pump(tester, downloads, locale: const Locale('fr'));

      expect(find.text('Annuler le téléchargement (1/2)'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Téléchargé')), findsOneWidget);
      await expectAccessible(tester);
    });
  });
}
