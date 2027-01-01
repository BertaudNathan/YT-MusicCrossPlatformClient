import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_header.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../application/library_fakes.dart';
import '../library_samples.dart';
import '../playlist_samples.dart';
import 'playlist_page_harness.dart';

FakePlaylistRepository _kept({
  Result<PlaylistDetails, LibraryFailure> next = const Err(
    LibraryFailure.offline,
  ),
}) => FakePlaylistRepository(kept: [samplePlaylist], next: next);

void main() {
  group('PlaylistPage', () {
    testWidgets('should show the playlist kept and its tracks', (tester) async {
      await PlaylistPageHarness(_kept()).pump(tester);

      expect(find.text('Pour courir'), findsNWidgets(2));
      expect(find.text('42 tracks · Private'), findsOneWidget);
      expect(find.text('Get Lucky'), findsOneWidget);
      expect(find.text('Give Life Back to Music'), findsOneWidget);
    });

    testWidgets('should show the image chosen on the device', (tester) async {
      final harness = PlaylistPageHarness(_kept());
      await harness.images.keep(running.id, sampleImage());

      await harness.pump(tester);

      final header = find.descendant(
        of: find.byType(CatalogPageHeader),
        matching: find.byType(ArtworkImage),
      );
      expect(tester.widget<ArtworkImage>(header).bytes, samplePng);
    });

    testWidgets('should sync the playlist when opened', (tester) async {
      final repository = _kept(next: Success(samplePlaylist));

      await PlaylistPageHarness(repository).pump(tester);

      expect(repository.synced, [running.id]);
      expect(
        find.textContaining('Synced on December 14, 2026'),
        findsOneWidget,
      );
    });

    testWidgets('should open a playlist synced within a day as it is', (
      tester,
    ) async {
      final repository = _kept()..recent = true;
      await PlaylistPageHarness(repository).pump(tester);

      expect(repository.asked, [const Duration(hours: 24)]);
      expect(repository.synced, isEmpty);
      expect(find.text('Get Lucky'), findsOneWidget);

      // À la demande, elle l'est toujours.
      await tester.tap(find.byTooltip('Sync playlist'));
      await tester.pumpAndSettle();
      expect(repository.synced, [running.id]);
    });

    testWidgets('should keep showing the playlist when offline', (
      tester,
    ) async {
      await PlaylistPageHarness(_kept()).pump(tester);

      expect(
        find.textContaining("You're offline. Playlist as of December 14, 2026"),
        findsOneWidget,
      );
    });

    testWidgets('should sync again on demand', (tester) async {
      final repository = _kept();
      await PlaylistPageHarness(repository).pump(tester);

      await tester.tap(find.byTooltip('Sync playlist'));
      await tester.pumpAndSettle();

      expect(repository.synced, hasLength(2));
    });

    testWidgets('should refuse a second sync while one runs', (tester) async {
      final repository = _kept()..gate = Completer<void>();
      await PlaylistPageHarness(repository).pump(tester, settle: false);
      await tester.pump();

      expect(find.text('Syncing the playlist…'), findsOneWidget);
      final button = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.sync),
      );
      expect(button.onPressed, isNull);

      repository.gate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('should play the playlist from the tapped track', (
      tester,
    ) async {
      final page = PlaylistPageHarness(_kept());
      await page.pump(tester);

      await tester.ensureVisible(find.text('Give Life Back to Music'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Give Life Back to Music'));
      await tester.pumpAndSettle();

      final queue = page.playerOf(tester).queue;
      expect(queue?.tracks.map((t) => t.title), [
        'Get Lucky',
        'Give Life Back to Music',
      ]);
      expect(queue?.index, 1);
    });

    testWidgets('should play the playlist from the start', (tester) async {
      final page = PlaylistPageHarness(_kept());
      await page.pump(tester);

      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      expect(page.playerOf(tester).queue?.index, 0);
      expect(page.playerOf(tester).queue?.shuffled, isFalse);
    });

    testWidgets('should only choose how Play plays with Shuffle', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final page = PlaylistPageHarness(_kept());
      await page.pump(tester);
      bool? on() => tester
          .getSemantics(find.text('Shuffle'))
          .flagsCollection
          .isToggled
          .toBoolOrNull();
      expect(on(), isFalse);

      await tester.tap(find.text('Shuffle'));
      await tester.pumpAndSettle();
      expect(on(), isTrue);
      expect(page.playerOf(tester).queue, isNull);

      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      final queue = page.playerOf(tester).queue;
      expect(queue?.shuffled, isTrue);
      expect(queue?.tracks, hasLength(2));
      handle.dispose();
    });

    testWidgets('should find the choice again for this playlist only', (
      tester,
    ) async {
      final page = PlaylistPageHarness(_kept());
      await page.shuffled.setShuffled(running.id, shuffled: true);
      await page.pump(tester);

      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      expect(page.playerOf(tester).queue?.shuffled, isTrue);

      await tester.tap(find.text('Shuffle'));
      await tester.pumpAndSettle();
      expect(await page.shuffled.isShuffled(running.id), isFalse);
      expect(await page.shuffled.isShuffled(party.id), isFalse);
    });

    testWidgets('should say when the playlist has no tracks', (tester) async {
      final empty = FakePlaylistRepository(
        kept: [PlaylistDetails(playlist: running, syncedAt: syncedAt)],
        next: const Err(LibraryFailure.offline),
      );
      await PlaylistPageHarness(empty).pump(tester);

      expect(find.text('This playlist has no tracks.'), findsOneWidget);
      expect(find.text('Play'), findsNothing);
    });

    testWidgets('should say when the playlist no longer exists', (
      tester,
    ) async {
      final repository = _kept(next: const Err(LibraryFailure.notFound));
      await PlaylistPageHarness(repository).pump(tester);

      expect(find.text('This playlist no longer exists.'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Get Lucky'), findsNothing);
    });

    testWidgets('should be accessible, in both themes', (tester) async {
      final handle = tester.ensureSemantics();
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        await PlaylistPageHarness(_kept()).pump(tester, theme: theme);
        await expectAccessible(tester);
      }
      handle.dispose();
    });

    testWidgets('should not overflow at 200 % text', (tester) async {
      await PlaylistPageHarness(_kept()).pump(tester, textScale: 2);

      expect(tester.takeException(), isNull);
    });

    testWidgets('should speak French', (tester) async {
      await PlaylistPageHarness(_kept())
          .pump(tester, locale: const Locale('fr'));

      expect(find.text('42 titres · Privée'), findsOneWidget);
      expect(find.text('Aléatoire'), findsOneWidget);
      expect(
        find.textContaining('Hors connexion. Playlist du 14 décembre 2026'),
        findsOneWidget,
      );
    });
  });

  group('PlaylistPage never opened on this device', () {
    testWidgets('should tell while the first sync runs', (tester) async {
      final repository = FakePlaylistRepository()..gate = Completer<void>();
      await PlaylistPageHarness(repository).pump(tester, settle: false);
      await tester.pump();

      expect(find.bySemanticsLabel('Syncing the playlist…'), findsOneWidget);

      repository.gate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('should explain the playlist needs a network the first time', (
      tester,
    ) async {
      final repository = FakePlaylistRepository(
        next: const Err(LibraryFailure.offline),
      );
      await PlaylistPageHarness(repository).pump(tester);

      expect(
        find.text(
          "You're offline. This playlist will appear once you're back online.",
        ),
        findsOneWidget,
      );
      await expectAccessible(tester);
    });

    testWidgets('should show the playlist once a retry succeeds', (
      tester,
    ) async {
      final repository = FakePlaylistRepository(
        next: const Err(LibraryFailure.unexpected),
      );
      await PlaylistPageHarness(repository).pump(tester);
      expect(
        find.text("This playlist couldn't be loaded. Try again."),
        findsOneWidget,
      );

      repository.next = Success(samplePlaylist);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Get Lucky'), findsOneWidget);
      expect(repository.synced, hasLength(2));
    });
  });
}
