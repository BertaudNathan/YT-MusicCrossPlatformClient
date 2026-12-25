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
import 'playlist_page_harness.dart';

PlaylistPageHarness _harness() => PlaylistPageHarness(
  FakePlaylistRepository(
    kept: [samplePlaylist],
    next: const Err(LibraryFailure.offline),
  ),
);

/// Ouvre le choix de la playlist depuis le menu du premier titre.
Future<void> _choosePlaylist(WidgetTester tester) async {
  final menu = find.byTooltip('More actions for ${luckyInPlaylist.title}');
  await tester.ensureVisible(menu.first);
  await tester.pumpAndSettle();
  await tester.tap(menu.first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Add to a playlist'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('should add the track to the chosen playlist and say so', (
    tester,
  ) async {
    final harness = _harness();
    await harness.pump(tester);

    await _choosePlaylist(tester);
    expect(find.text('Add to a playlist'), findsOneWidget);
    await tester.tap(find.text('Soirée'));
    await tester.pumpAndSettle();

    final [(id, track)] = harness.edits.added;
    expect((id, track.id), (party.id, luckyInPlaylist.id));
    expect(track.title, luckyInPlaylist.title);
    expect(track.duration, luckyInPlaylist.duration);
    expect(find.text('Add to a playlist'), findsNothing);
    expect(
      find.text('“${luckyInPlaylist.title}” added to “Soirée”.'),
      findsOneWidget,
    );
  });

  testWidgets('should say when the playlist already has the track', (
    tester,
  ) async {
    final harness = _harness()..edits.alreadyThere = true;
    await harness.pump(tester);

    await _choosePlaylist(tester);
    await tester.tap(find.text('Soirée'));
    await tester.pumpAndSettle();

    expect(
      find.text('“${luckyInPlaylist.title}” is already in “Soirée”.'),
      findsOneWidget,
    );
  });

  testWidgets('should add nothing when closed without choosing', (
    tester,
  ) async {
    final harness = _harness();
    await harness.pump(tester);

    await _choosePlaylist(tester);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(harness.edits.added, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('should say where to create a first playlist', (tester) async {
    final harness = _harness()..library.kept = Library(syncedAt: syncedAt);
    await harness.pump(tester);

    await _choosePlaylist(tester);

    expect(find.text('No playlists yet.'), findsOneWidget);
    expect(find.text('Create one from your library.'), findsOneWidget);
  });

  testWidgets('should sync a library never opened on this device', (
    tester,
  ) async {
    final harness = _harness()..library.kept = null;
    await harness.pump(tester);

    await _choosePlaylist(tester);

    expect(find.text('Try again'), findsOneWidget);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should be accessible, at 200 % text too ($name)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final scale in [1.0, 2.0]) {
        await _harness().pump(tester, theme: theme, textScale: scale);
        await _choosePlaylist(tester);
        await expectAccessible(tester);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
      handle.dispose();
    });
  }
}
