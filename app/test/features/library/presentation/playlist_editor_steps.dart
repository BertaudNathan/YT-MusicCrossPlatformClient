import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';

import '../application/library_fakes.dart';
import '../library_samples.dart';
import 'playlist_page_harness.dart';

final PlaylistTrack lucky = onRow(luckyInPlaylist, 'a');
final PlaylistTrack give = onRow(giveInPlaylist, 'b');
final PlaylistTrack added = onRow(newTrack, 'c');

PlaylistPageHarness editorHarness() => PlaylistPageHarness(
  FakePlaylistRepository(
    kept: [
      PlaylistDetails(
        playlist: running,
        syncedAt: syncedAt,
        tracks: [lucky, give, added],
      ),
    ],
    next: const Err(LibraryFailure.offline),
  ),
);

/// Ouvre la page puis son mode édition, toute la playlist à l'écran.
Future<PlaylistPageHarness> openEditor(
  WidgetTester tester, {
  double width = 800,
  double textScale = 1,
  ThemeData? theme,
  bool overLibrary = false,
}) async {
  tester.view
    ..physicalSize = Size(width, 1400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final harness = editorHarness();
  await harness.pump(
    tester,
    textScale: textScale,
    theme: theme,
    overLibrary: overLibrary,
  );
  await press(tester, 'Edit tracks');
  return harness;
}

/// Touche le bouton [label], avec son texte ou réduit à son pictogramme.
Future<void> press(WidgetTester tester, String label) async {
  final text = find.text(label);
  await tester.tap(text.evaluate().isEmpty ? find.byTooltip(label) : text.last);
  await tester.pumpAndSettle();
}

Future<void> chooseMore(WidgetTester tester, String action) async {
  await tester.tap(find.byTooltip('More actions for the selection'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

Future<void> pick(WidgetTester tester, PlaylistTrack track) =>
    press(tester, track.title);

/// Titres de la playlist, de haut en bas.
List<String> orderOf(WidgetTester tester) {
  final tops = {
    for (final PlaylistTrack(:title) in [lucky, give, added])
      if (find.text(title).evaluate().isNotEmpty)
        title: tester.getTopLeft(find.text(title)).dy,
  };
  return tops.keys.toList()..sort((a, b) => tops[a]!.compareTo(tops[b]!));
}

/// Fait glisser la poignée [index] de [distance].
Future<void> dragRow(WidgetTester tester, int index, double distance) async {
  final handle = find.byIcon(Icons.drag_handle).at(index);
  final gesture = await tester.startGesture(tester.getCenter(handle));
  await tester.pump();
  for (var step = 0; step < 10; step++) {
    await gesture.moveBy(Offset(0, distance / 10));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

Future<void> pressKeys(
  WidgetTester tester,
  LogicalKeyboardKey modifier,
  LogicalKeyboardKey key,
) async {
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(modifier);
  await tester.pumpAndSettle();
}
