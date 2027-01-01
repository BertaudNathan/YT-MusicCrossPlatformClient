import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_form.dart';

import '../../downloads/presentation/download_doubles.dart';
import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../application/library_fakes.dart';
import '../library_samples.dart';
import '../playlist_samples.dart';
import 'playlist_page_harness.dart';

PlaylistPageHarness _harness({PlaylistDetails? details}) => PlaylistPageHarness(
  FakePlaylistRepository(
    kept: [details ?? samplePlaylist],
    next: const Err(LibraryFailure.offline),
  ),
);

void _onScreen(WidgetTester tester, double width) {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _choose(WidgetTester tester, String action) async {
  // « Modifier » est un pictogramme, à côté du nom.
  final byName = find.text(action);
  await tester.tap(action == 'Edit' ? find.byTooltip(action) : byName);
  await tester.pumpAndSettle();
}

const List<(String, IconData)> _actions = [
  ('Play', Icons.play_arrow),
  ('Shuffle', Icons.shuffle),
  ('Edit tracks', Icons.checklist),
  ('Delete', Icons.delete_outline),
];

void main() {
  testWidgets('should download the whole playlist', (tester) async {
    final downloads = DownloadDoubles();
    await _harness().pump(tester, downloads: downloads);

    await _choose(tester, 'Download');

    expect(
      downloads.transfers.asked.map((id) => id.value),
      samplePlaylist.tracks.map((track) => track.id.value),
    );
    expect(find.text('Cancel download (0/2)'), findsOneWidget);
  });

  group('The actions of a playlist', () {
    testWidgets('should have icons and words, with room', (tester) async {
      _onScreen(tester, 800);
      await _harness().pump(tester);

      for (final (label, icon) in _actions) {
        expect(find.text(label), findsOneWidget);
        expect(find.byIcon(icon), findsOneWidget);
      }
    });

    for (final (screen, width) in [('phone', 360.0), ('computer', 1200.0)]) {
      testWidgets('should sit on one line, icons only, on a $screen', (
        tester,
      ) async {
        _onScreen(tester, width);
        await _harness().pump(tester);

        final line = tester.getCenter(find.byTooltip('Play')).dy;
        for (final (label, _) in _actions) {
          expect(find.text(label), findsNothing);
          expect(tester.getCenter(find.byTooltip(label)).dy, line);
        }
      });
    }

    testWidgets('should have Edit beside the name, at any width', (
      tester,
    ) async {
      for (final width in [360.0, 800.0, 1200.0]) {
        _onScreen(tester, width);
        await _harness().pump(tester);

        final name = tester.getRect(find.text('Pour courir').first);
        final edit = tester.getRect(find.byTooltip('Edit'));
        expect(edit.center.dy, closeTo(name.center.dy, 1));
        expect(edit.left, greaterThanOrEqualTo(name.right));
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('should still edit and delete an empty playlist', (
      tester,
    ) async {
      final empty = PlaylistDetails(
        playlist: running,
        description: '',
        syncedAt: syncedAt,
      );
      await _harness(details: empty).pump(tester);

      expect(find.text('Play'), findsNothing);
      expect(find.text('Shuffle'), findsNothing);
      expect(find.byTooltip('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('This playlist has no tracks.'), findsOneWidget);
    });
  });

  group('Editing a playlist', () {
    testWidgets('should start from the playlist as it is', (tester) async {
      final harness = _harness();
      await harness.images.keep(running.id, sampleImage());
      await harness.pump(tester);

      await _choose(tester, 'Edit');

      expect(find.text('Edit the playlist'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Pour courir'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Le dimanche'), findsOneWidget);
      final preview = find.descendant(
        of: find.byType(PlaylistForm),
        matching: find.byType(ArtworkImage),
      );
      expect(tester.widget<ArtworkImage>(preview).bytes, samplePng);
    });

    testWidgets('should save what changed, close and say so', (tester) async {
      final harness = _harness();
      await harness.pump(tester);
      await _choose(tester, 'Edit');

      await tester.enterText(find.byType(TextFormField).first, 'Road trip');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final [(id, draft)] = harness.edits.updated;
      expect((id, draft.title.value), (running.id, 'Road trip'));
      expect(draft.description.value, 'Le dimanche');
      expect(draft.visibility, PlaylistVisibility.private);
      expect(draft.image, isNull);
      expect(find.text('Edit the playlist'), findsNothing);
      expect(find.text('Playlist “Road trip” saved.'), findsOneWidget);
    });

    testWidgets('should save nothing on a tap outside', (tester) async {
      _onScreen(tester, 800);
      final harness = _harness();
      await harness.pump(tester);
      await _choose(tester, 'Edit');

      await tester.tapAt(const Offset(5, 450));
      await tester.pumpAndSettle();

      expect(find.text('Edit the playlist'), findsNothing);
      expect(harness.edits.updated, isEmpty);
    });

    testWidgets('should wait for the description, not to erase it', (
      tester,
    ) async {
      final unknown = PlaylistDetails(playlist: running, syncedAt: syncedAt);
      await _harness(details: unknown).pump(tester);

      await _choose(tester, 'Edit');

      expect(find.text('Edit the playlist'), findsNothing);
    });
  });

  group('Deleting a playlist', () {
    testWidgets('should ask first, naming the playlist', (tester) async {
      final harness = _harness();
      await harness.pump(tester);

      await _choose(tester, 'Delete');

      expect(find.text('Delete this playlist?'), findsOneWidget);
      expect(find.textContaining('“Pour courir” will be'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(harness.edits.deleted, isEmpty);
    });

    for (final overLibrary in [true, false]) {
      testWidgets('should delete it and show the library '
          '(${overLibrary ? 'opened from it' : 'opened by a link'})', (
        tester,
      ) async {
        final harness = _harness();
        await harness.pump(tester, overLibrary: overLibrary);
        await _choose(tester, 'Delete');

        await tester.tap(find.text('Delete').last);
        await tester.pumpAndSettle();

        expect([for (final p in harness.edits.deleted) p.id], [running.id]);
        expect(find.text('Library page'), findsOneWidget);
        expect(find.text('Playlist “Pour courir” deleted.'), findsOneWidget);
      });
    }
  });

  testWidgets("should not offer to edit a playlist that isn't the account's", (
    tester,
  ) async {
    final harness = _harness()..library.kept = Library(syncedAt: syncedAt);

    await harness.pump(tester);

    expect(find.text('Play'), findsOneWidget);
    expect(find.byTooltip('Edit'), findsNothing);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('should keep the icon buttons accessible on a phone', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    _onScreen(tester, 360);
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      await _harness().pump(tester, theme: theme);
      await expectAccessible(tester);
    }
    handle.dispose();
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should keep both dialogs accessible ($name)', (tester) async {
      final handle = tester.ensureSemantics();
      for (final action in ['Edit', 'Delete']) {
        await _harness().pump(tester, theme: theme);
        await _choose(tester, action);
        await expectAccessible(tester);
        await tester.pumpWidget(const SizedBox());
      }
      handle.dispose();
    });
  }
}
