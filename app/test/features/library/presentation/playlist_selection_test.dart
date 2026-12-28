import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';

import '../library_samples.dart';
import 'playlist_editor_steps.dart';

void main() {
  testWidgets('should like then unlike the selected tracks', (tester) async {
    final harness = await openEditor(tester);
    await pick(tester, lucky);
    await pick(tester, added);

    await chooseMore(tester, 'Like all');
    expect(find.text('Tracks liked.'), findsOneWidget);
    // Déjà aimé, « Get Lucky » n'est pas envoyé une seconde fois.
    expect(
      [for (final r in harness.ratings.rated) (r.track.id, r.liked)],
      [(added.id, true)],
    );

    harness.ratings.rated.clear();
    await chooseMore(tester, 'Unlike all');
    expect(
      [for (final r in harness.ratings.rated) (r.track.id, r.liked)],
      [(lucky.id, false), (added.id, false)],
    );
    // La playlist, elle, n'a pas changé.
    expect(harness.edits.arranged, isEmpty);
  });

  testWidgets('should add the selected tracks to several playlists', (
    tester,
  ) async {
    final other = LibraryPlaylist(
      id: libraryIdOf(LibraryItemKind.playlist, 'PLother'),
      title: 'Au calme',
      trackCount: 0,
      visibility: PlaylistVisibility.private,
    );
    final harness = editorHarness()
      ..library.kept = Library(
        syncedAt: syncedAt,
        playlists: [running, party, other],
      );
    tester.view
      ..physicalSize = const Size(800, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await harness.pump(tester);
    await press(tester, 'Edit tracks');
    await pick(tester, lucky);
    await pick(tester, give);

    await chooseMore(tester, 'Add to playlists');
    // Les titres sont déjà dans la playlist ouverte.
    final dialog = find.byType(Dialog);
    expect(
      find.descendant(of: dialog, matching: find.text(running.title)),
      findsNothing,
    );
    await press(tester, party.title);
    await press(tester, other.title);
    await press(tester, 'Add');

    expect(harness.edits.added, [
      (party.id, lucky),
      (party.id, give),
      (other.id, lucky),
      (other.id, give),
    ]);
    expect(find.text('Added to Soirée, Au calme.'), findsOneWidget);
  });

  testWidgets('should say when the chosen playlist has them all', (
    tester,
  ) async {
    final harness = await openEditor(tester);
    harness.edits.alreadyThere = true;
    await pick(tester, lucky);

    await chooseMore(tester, 'Add to playlists');
    await press(tester, party.title);
    await press(tester, 'Add');

    expect(find.text('Already in Soirée.'), findsOneWidget);
  });
}
