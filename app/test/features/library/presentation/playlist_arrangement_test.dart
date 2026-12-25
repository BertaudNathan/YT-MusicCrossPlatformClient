import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../application/library_fakes.dart';
import '../library_samples.dart';
import 'playlist_page_harness.dart';

PlaylistPageHarness _harness([List<PlaylistTrack>? tracks]) =>
    PlaylistPageHarness(
      FakePlaylistRepository(
        kept: [
          PlaylistDetails(
            playlist: running,
            syncedAt: syncedAt,
            tracks: tracks ?? [luckyInPlaylist, giveInPlaylist, newTrack],
          ),
        ],
        next: const Err(LibraryFailure.offline),
      ),
    );

/// Agrandit la fenêtre : toute la playlist tient à l'écran.
void _tall(WidgetTester tester, {double width = 800}) {
  tester.view
    ..physicalSize = Size(width, 1400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _open(WidgetTester tester, PlaylistTrack track) async {
  await tester.tap(find.byTooltip('More actions for ${track.title}').first);
  await tester.pumpAndSettle();
}

Future<void> _choose(
  WidgetTester tester,
  PlaylistTrack track,
  String action,
) async {
  await _open(tester, track);
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('should remove a track from its menu and say so', (tester) async {
    _tall(tester);
    final harness = _harness();
    await harness.pump(tester);

    await _choose(tester, giveInPlaylist, 'Remove from the playlist');

    expect(harness.edits.removed, [(running.id, giveInPlaylist.id, 0)]);
    expect(
      find.text('“${giveInPlaylist.title}” removed from “Pour courir”.'),
      findsOneWidget,
    );
  });

  testWidgets('should move a track from its menu and announce its place', (
    tester,
  ) async {
    _tall(tester);
    final harness = _harness();
    await harness.pump(tester);

    await _choose(tester, giveInPlaylist, 'Move up');
    await _choose(tester, giveInPlaylist, 'Move down');

    expect(harness.edits.moved, [
      (running.id, giveInPlaylist.id, null),
      (running.id, giveInPlaylist.id, luckyInPlaylist.id),
    ]);
    expect(tester.takeAnnouncements().map((a) => a.message), [
      '“${giveInPlaylist.title}” is now number 1 of 3.',
      '“${giveInPlaylist.title}” is now number 2 of 3.',
    ]);
  });

  testWidgets('should not move the ends out of the playlist', (tester) async {
    _tall(tester);
    await _harness().pump(tester);

    await _open(tester, luckyInPlaylist);
    expect(find.text('Move up'), findsNothing);
    expect(find.text('Move down'), findsOneWidget);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await _open(tester, newTrack);
    expect(find.text('Move up'), findsOneWidget);
    expect(find.text('Move down'), findsNothing);
  });

  testWidgets('should move a track dragged by its handle', (tester) async {
    _tall(tester);
    final harness = _harness();
    await harness.pump(tester);

    await _drag(tester, find.byIcon(Icons.drag_handle).first);

    expect(harness.edits.moved, [
      (running.id, luckyInPlaylist.id, newTrack.id),
    ]);
    // Montré à sa place tout de suite.
    expect(
      tester.getTopLeft(find.text(luckyInPlaylist.title)).dy,
      greaterThan(tester.getTopLeft(find.text(newTrack.title)).dy),
    );
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('should stay in place once the last duplicate is gone', (
    tester,
  ) async {
    final many = [
      for (var i = 0; i < 30; i++)
        PlaylistTrack(
          id: LibraryId.create(
            LibraryItemKind.track,
            'track${'$i'.padLeft(6, '0')}',
          ).fold((id) => id, (_) => throw StateError('invalid')),
          title: 'Track $i',
        ),
    ];
    final harness = _harness([...many, many.first]);
    await harness.pump(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    double offset() => tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .pixels;
    final before = offset();

    harness.repository.next = Success(
      PlaylistDetails(playlist: running, syncedAt: syncedAt, tracks: many),
    );
    await harness.repository.sync(running.id);
    await tester.pumpAndSettle();

    expect(find.byType(ReorderableListView), findsOneWidget);
    expect(before, greaterThan(0));
    expect(offset(), before);
  });

  testWidgets('should move a track held then dragged on a phone', (
    tester,
  ) async {
    _tall(tester, width: 400);
    final harness = _harness();
    await harness.pump(tester);
    expect(find.byIcon(Icons.drag_handle), findsNothing);

    await _drag(tester, find.text(luckyInPlaylist.title), hold: true);

    expect(harness.edits.moved, [
      (running.id, luckyInPlaylist.id, newTrack.id),
    ]);
  });

  testWidgets('should only remove one copy of a duplicate, and not move', (
    tester,
  ) async {
    _tall(tester);
    final harness = _harness([
      luckyInPlaylist,
      giveInPlaylist,
      luckyInPlaylist,
    ]);
    await harness.pump(tester);

    expect(
      find.text('Remove the duplicates to change the order of the tracks.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.drag_handle), findsNothing);
    await _open(tester, luckyInPlaylist);
    expect(find.text('Move down'), findsNothing);
    await tester.tap(find.text('Remove from the playlist'));
    await tester.pumpAndSettle();

    expect(harness.edits.removed, [(running.id, luckyInPlaylist.id, 1)]);
  });

  testWidgets('should not arrange a playlist out of the library', (
    tester,
  ) async {
    _tall(tester);
    final harness = _harness()
      ..library.kept = Library(syncedAt: syncedAt, playlists: [party]);
    await harness.pump(tester);

    expect(find.byIcon(Icons.drag_handle), findsNothing);
    await _open(tester, giveInPlaylist);
    expect(find.text('Add to a playlist'), findsOneWidget);
    expect(find.text('Move up'), findsNothing);
    expect(find.text('Remove from the playlist'), findsNothing);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets(
      'should be accessible, wide or narrow ($name)',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final (width, scale) in [
          (800.0, 1.0),
          (400.0, 1.0),
          (400.0, 2.0),
        ]) {
          _tall(tester, width: width);
          await _harness().pump(tester, theme: theme, textScale: scale);
          await expectAccessible(tester);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        }
        handle.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.windows,
      }),
    );
  }
}

/// Fait glisser [from] sous le dernier titre.
Future<void> _drag(
  WidgetTester tester,
  Finder from, {
  bool hold = false,
}) async {
  final gesture = await tester.startGesture(tester.getCenter(from));
  await tester.pump(hold ? kLongPressTimeout * 2 : kPressTimeout);
  for (var step = 0; step < 10; step++) {
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}
