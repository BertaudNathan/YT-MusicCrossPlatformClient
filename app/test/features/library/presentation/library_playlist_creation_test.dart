import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/playlist_creation.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../application/library_fakes.dart';
import '../library_samples.dart';
import '../playlist_samples.dart';
import 'library_page_harness.dart';

LibraryPageHarness _harness() => LibraryPageHarness(
  FakeLibraryRepository(
    kept: sampleLibrary,
    next: const Err(LibraryFailure.offline),
  ),
);

void _onScreen(WidgetTester tester, double width) {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _openDialog(
  WidgetTester tester,
  LibraryPageHarness harness,
) async {
  await harness.pump(tester);
  await tester.tap(find.text('Create a playlist'));
  await tester.pumpAndSettle();
}

void main() {
  group('Creating a playlist from the library', () {
    testWidgets('should offer it in words when there is room', (tester) async {
      _onScreen(tester, 1200);
      await _harness().pump(tester);

      expect(find.text('Create a playlist'), findsOneWidget);
    });

    testWidgets('should offer it as a labelled + on a phone', (tester) async {
      _onScreen(tester, 400);
      await _harness().pump(tester);

      expect(find.text('Create a playlist'), findsNothing);
      expect(find.byTooltip('Create a playlist'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('should create it from the dialog, which then closes', (
      tester,
    ) async {
      _onScreen(tester, 1200);
      final harness = _harness();
      await _openDialog(tester, harness);

      expect(find.text('New playlist'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'Road trip');
      await tester.tap(find.text('Create the playlist'));
      await tester.pumpAndSettle();

      expect(
        [for (final d in harness.creations.created) d.title.value],
        ['Road trip'],
      );
      expect(find.text('New playlist'), findsNothing);
    });

    testWidgets('should close the dialog on a tap outside, creating nothing', (
      tester,
    ) async {
      _onScreen(tester, 1200);
      final harness = _harness();
      await _openDialog(tester, harness);

      await tester.tapAt(const Offset(5, 450));
      await tester.pumpAndSettle();

      expect(find.text('New playlist'), findsNothing);
      expect(harness.creations.created, isEmpty);
    });

    testWidgets('should show a playlist not synced yet, first, not openable', (
      tester,
    ) async {
      final harness = _harness()
        ..creations = FakePlaylistCreations([
          PendingPlaylist(key: 'k', draft: sampleDraft()),
        ]);
      await harness.pump(tester);

      expect(find.text('Not synced yet · Unlisted'), findsOneWidget);
      final pending = tester.getTopLeft(find.text('Road trip'));
      expect(
        pending.dy,
        lessThan(tester.getTopLeft(find.text('Pour courir')).dy),
      );
      final tile = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('Road trip'),
          matching: find.byType(ListTile),
        ),
      );
      expect(tile.onTap, isNull);
    });

    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('should keep the dialog accessible ($name)', (tester) async {
        _onScreen(tester, 1200);
        final harness = _harness();
        await harness.pump(tester, theme: theme);
        await tester.tap(find.text('Create a playlist'));
        await tester.pumpAndSettle();

        await expectAccessible(tester);
      });
    }

    testWidgets('should show the image chosen on the device', (tester) async {
      final harness = _harness()
        ..creations = FakePlaylistCreations([
          PendingPlaylist(key: 'k', draft: sampleDraft(withImage: true)),
        ]);
      await harness.images.keep(running.id, sampleImage(side: 2));
      await harness.pump(tester);

      expect(_artworkOf(tester, 'Road trip').bytes, samplePng);
      expect(_artworkOf(tester, 'Pour courir').bytes, samplePngOf(2));
      expect(_artworkOf(tester, 'Soirée').bytes, isNull);
    });
  });
}

ArtworkImage _artworkOf(WidgetTester tester, String title) =>
    tester.widget<ArtworkImage>(
      find.descendant(
        of: find.ancestor(
          of: find.text(title),
          matching: find.byType(ListTile),
        ),
        matching: find.byType(ArtworkImage),
      ),
    );
