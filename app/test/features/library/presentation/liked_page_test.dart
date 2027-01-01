import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../application/library_fakes.dart';
import '../library_samples.dart';
import 'library_page_harness.dart';

FakeLibraryRepository _kept([Library? library]) => FakeLibraryRepository(
  kept: library ?? sampleLibrary,
  next: const Err(LibraryFailure.offline),
);

Future<void> _openMenu(WidgetTester tester, String track) async {
  await tester.tap(find.byTooltip('More actions for $track'));
  await tester.pumpAndSettle();
}

void main() {
  group('Liked songs playlist', () {
    testWidgets('should head the playlists, with its own details', (
      tester,
    ) async {
      await LibraryPageHarness(_kept()).pump(tester);

      expect(find.widgetWithText(Tab, 'Liked songs'), findsNothing);
      expect(find.text('2 tracks · Automatic playlist'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Liked songs')).dy,
        lessThan(tester.getTopLeft(find.text('Pour courir')).dy),
      );
    });

    testWidgets('should play, shuffle and download like a playlist', (
      tester,
    ) async {
      final page = LibraryPageHarness(_kept());
      await page.pump(tester);
      await openLikedSongs(tester);

      for (final action in ['Play', 'Shuffle', 'Download']) {
        expect(find.text(action), findsOneWidget);
      }
      await tester.tap(find.text('Shuffle'));
      await tester.pumpAndSettle();
      expect(page.playerOf(tester).queue, isNull);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      final queue = page.playerOf(tester).queue;
      expect(queue?.tracks, hasLength(2));
      expect(queue?.shuffled, isTrue);
    });

    testWidgets('should not be renamed, rearranged or deleted', (tester) async {
      await LibraryPageHarness(_kept()).pump(tester);
      await openLikedSongs(tester);

      for (final action in ['Edit', 'Edit tracks', 'Delete']) {
        expect(find.text(action), findsNothing);
        expect(find.byTooltip(action), findsNothing);
      }
      await _openMenu(tester, 'Give Life Back to Music');
      expect(find.text('Move up'), findsNothing);
      expect(find.text('Remove from the playlist'), findsNothing);
      expect(find.text('Add to a playlist'), findsOneWidget);
      expect(find.text('Remove from liked tracks'), findsOneWidget);
    });

    testWidgets('should say when nothing is liked yet', (tester) async {
      await LibraryPageHarness(
        _kept(Library(syncedAt: syncedAt, playlists: [running])),
      ).pump(tester);
      expect(find.text('No tracks · Automatic playlist'), findsOneWidget);

      await openLikedSongs(tester);

      expect(find.text('No liked songs yet.'), findsOneWidget);
      expect(find.text('Play'), findsNothing);
    });

    testWidgets('should speak French', (tester) async {
      await LibraryPageHarness(_kept())
          .pump(tester, locale: const Locale('fr'));
      expect(find.text('2 titres · Playlist automatique'), findsOneWidget);

      await tester.tap(find.text('Titres aimés'));
      await tester.pumpAndSettle();

      expect(find.text('Titres aimés'), findsWidgets);
      expect(find.text('Aléatoire'), findsOneWidget);
    });

    for (final (label, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('should meet accessibility guidelines ($label)', (
        tester,
      ) async {
        await LibraryPageHarness(_kept()).pump(tester, theme: theme);
        await openLikedSongs(tester);

        await expectAccessible(tester);
      });
    }
  });
}
