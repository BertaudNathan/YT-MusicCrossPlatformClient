import 'dart:async';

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

FakeLibraryRepository _kept({
  Result<Library, LibraryFailure> next = const Err(LibraryFailure.offline),
}) => FakeLibraryRepository(kept: sampleLibrary, next: next);

Future<void> _openTab(WidgetTester tester, String tab) async {
  await tester.tap(find.widgetWithText(Tab, tab));
  await tester.pumpAndSettle();
}

Future<void> _openLikedTab(WidgetTester tester) =>
    _openTab(tester, 'Liked songs');

void main() {
  group('LibraryPage', () {
    testWidgets('should show the playlists kept with their details', (
      tester,
    ) async {
      await LibraryPageHarness(_kept()).pump(tester);

      expect(find.text('Pour courir'), findsOneWidget);
      expect(find.text('42 tracks · Private'), findsOneWidget);
      expect(find.text('1 track · Public'), findsOneWidget);
    });

    testWidgets('should sync the library when opened', (tester) async {
      final repository = _kept(next: Success(sampleLibrary));

      await LibraryPageHarness(repository).pump(tester);

      expect(repository.syncs, 1);
      expect(
        find.textContaining('Synced on December 14, 2026'),
        findsOneWidget,
      );
    });

    testWidgets('should keep showing the library when offline', (tester) async {
      await LibraryPageHarness(_kept()).pump(tester);

      expect(
        find.textContaining("You're offline. Library as of December 14, 2026"),
        findsOneWidget,
      );
      expect(find.text('Pour courir'), findsOneWidget);
    });

    testWidgets('should tell when the sync failed for another reason', (
      tester,
    ) async {
      final repository = _kept(next: const Err(LibraryFailure.unavailable));

      await LibraryPageHarness(repository).pump(tester);

      expect(
        find.textContaining("Couldn't sync. Library as of"),
        findsOneWidget,
      );
    });

    testWidgets('should tell while it syncs and refuse a second sync', (
      tester,
    ) async {
      final repository = _kept()..gate = Completer<void>();
      await LibraryPageHarness(repository).pump(tester, settle: false);
      await tester.pump();

      expect(find.text('Syncing your library…'), findsOneWidget);
      final button = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.sync),
      );
      expect(button.onPressed, isNull);

      repository.gate!.complete();
      await tester.pumpAndSettle();
      expect(repository.syncs, 1);
    });

    testWidgets('should sync again on demand', (tester) async {
      final repository = _kept();
      await LibraryPageHarness(repository).pump(tester);

      await tester.tap(find.byTooltip('Sync library'));
      await tester.pumpAndSettle();

      expect(repository.syncs, 2);
    });

    testWidgets('should play the liked songs from the tapped one', (
      tester,
    ) async {
      final page = LibraryPageHarness(_kept());
      await page.pump(tester);
      await _openLikedTab(tester);

      await tester.tap(find.text('Give Life Back to Music'));
      await tester.pumpAndSettle();

      final queue = page.playerOf(tester).queue;
      expect(queue?.tracks.map((t) => t.title), [
        'Get Lucky',
        'Give Life Back to Music',
      ]);
      expect(queue?.index, 1);
    });

    testWidgets('should play every liked song from the most recent', (
      tester,
    ) async {
      final page = LibraryPageHarness(_kept());
      await page.pump(tester);
      await _openLikedTab(tester);

      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      expect(page.playerOf(tester).queue?.index, 0);
    });

    testWidgets('should add a liked song to the queue', (tester) async {
      final page = LibraryPageHarness(_kept());
      await page.pump(tester);
      await _openLikedTab(tester);

      await tester.tap(find.byTooltip('More actions for Get Lucky'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to queue'));
      await tester.pumpAndSettle();

      expect(page.playerOf(tester).queue?.tracks.single.title, 'Get Lucky');
    });

    testWidgets('should remove a song from the liked songs', (tester) async {
      final page = LibraryPageHarness(_kept());
      await page.pump(tester);
      await _openLikedTab(tester);

      await tester.tap(find.byTooltip('More actions for Get Lucky'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove from liked tracks'));
      await tester.pumpAndSettle();

      final rating = page.ratings.rated.single;
      expect((rating.track.id, rating.liked), (getLucky.id, false));
    });

    testWidgets('should say when the library is empty', (tester) async {
      final empty = FakeLibraryRepository(
        kept: Library(syncedAt: syncedAt),
        next: const Err(LibraryFailure.offline),
      );
      await LibraryPageHarness(empty).pump(tester);

      expect(find.text('No playlists yet.'), findsOneWidget);
      await _openTab(tester, 'Albums');
      expect(
        find.text('No saved albums yet. Save one from its page.'),
        findsOneWidget,
      );
      await _openTab(tester, 'Artists');
      expect(
        find.text('No saved artists yet. Save one from their page.'),
        findsOneWidget,
      );
      await _openLikedTab(tester);
      expect(find.text('No liked songs yet.'), findsOneWidget);
    });

    testWidgets('should be accessible on every tab, in both themes', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        await LibraryPageHarness(_kept())
            .pump(tester, theme: theme, saving: [savedAlbum, savedArtist]);
        await expectAccessible(tester);
        for (final tab in ['Albums', 'Artists', 'Liked songs']) {
          await _openTab(tester, tab);
          await expectAccessible(tester);
        }
      }
      handle.dispose();
    });

    testWidgets('should speak French', (tester) async {
      await LibraryPageHarness(_kept())
          .pump(tester, locale: const Locale('fr'));

      expect(find.text('Bibliothèque'), findsOneWidget);
      expect(find.text('42 titres · Privée'), findsOneWidget);
      expect(
        find.textContaining('Hors connexion. Bibliothèque du 14 décembre 2026'),
        findsOneWidget,
      );
    });
  });

  group('LibraryPage before the first sync', () {
    testWidgets('should tell while the first sync runs', (tester) async {
      final repository = FakeLibraryRepository()..gate = Completer<void>();
      await LibraryPageHarness(repository).pump(tester, settle: false);
      await tester.pump();

      expect(find.bySemanticsLabel('Syncing your library…'), findsOneWidget);
      expect(find.text('Playlists'), findsNothing);

      repository.gate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('should explain the library needs a network the first time', (
      tester,
    ) async {
      final repository = FakeLibraryRepository(
        next: const Err(LibraryFailure.offline),
      );
      await LibraryPageHarness(repository).pump(tester);

      expect(
        find.text(
          "You're offline. Your library will appear once you're back online.",
        ),
        findsOneWidget,
      );
      await expectAccessible(tester);
    });

    testWidgets('should show the library once a retry succeeds', (
      tester,
    ) async {
      final repository = FakeLibraryRepository(
        next: const Err(LibraryFailure.unexpected),
      );
      await LibraryPageHarness(repository).pump(tester);
      expect(
        find.text("Your library couldn't be loaded. Try again."),
        findsOneWidget,
      );

      repository.next = Success(sampleLibrary);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Pour courir'), findsOneWidget);
      expect(repository.syncs, 2);
    });
  });
}
