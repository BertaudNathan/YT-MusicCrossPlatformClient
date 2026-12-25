import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../library_samples.dart';
import 'playlist_editor_steps.dart';

void main() {
  testWidgets('should only show the editing tools while editing', (
    tester,
  ) async {
    await openEditor(tester);

    expect(find.byType(Checkbox), findsNWidgets(3));
    expect(find.byIcon(Icons.drag_handle), findsNWidgets(3));
    expect(find.byTooltip('Remove “${give.title}”'), findsOneWidget);
    expect(find.text('No track selected'), findsOneWidget);
    expect(find.text('Shuffle'), findsNothing);

    await press(tester, 'Cancel');

    expect(find.byType(Checkbox), findsNothing);
    expect(find.byIcon(Icons.drag_handle), findsNothing);
    expect(find.text('Shuffle'), findsOneWidget);
  });

  for (final width in [800.0, 400.0]) {
    testWidgets('should drag tracks, saved together ($width)', (tester) async {
      final harness = await openEditor(tester, width: width);

      await dragRow(tester, 0, 300);
      expect(orderOf(tester), [give.title, added.title, lucky.title]);
      expect(harness.edits.arranged, isEmpty);
      await press(tester, 'Save');

      expect(harness.edits.moved, [(running.id, lucky.row, added.row)]);
      expect(orderOf(tester), [give.title, added.title, lucky.title]);
      expect(find.text('Playlist “Pour courir” saved.'), findsOneWidget);
      expect(find.byType(Checkbox), findsNothing);
    });
  }

  testWidgets('should drag all the selected tracks', (tester) async {
    await openEditor(tester);
    await pick(tester, lucky);
    await pick(tester, give);
    expect(find.text('2 tracks selected'), findsOneWidget);

    await dragRow(tester, 0, 300);

    expect(orderOf(tester), [added.title, lucky.title, give.title]);
  });

  testWidgets('should cancel every change', (tester) async {
    final harness = await openEditor(tester);
    await dragRow(tester, 0, 300);

    await press(tester, 'Cancel');

    expect(harness.edits.arranged, isEmpty);
    expect(orderOf(tester), [lucky.title, give.title, added.title]);
  });

  testWidgets('should remove a track once confirmed', (tester) async {
    final harness = await openEditor(tester);

    await press(tester, 'Remove “${give.title}”');
    expect(find.text('Remove this track?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();
    expect(orderOf(tester), hasLength(3));

    await press(tester, 'Remove “${give.title}”');
    await press(tester, 'Remove');
    expect(orderOf(tester), [lucky.title, added.title]);
    await press(tester, 'Save');

    expect(harness.edits.removed, [(running.id, give.row, 0)]);
    expect(harness.edits.moved, isEmpty);
  });

  testWidgets('should remove the selected tracks once confirmed', (
    tester,
  ) async {
    final harness = await openEditor(tester);
    final button = find.widgetWithText(FilledButton, 'Remove selection');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    await pick(tester, lucky);
    await pick(tester, added);

    await press(tester, 'Remove selection');
    expect(find.text('Remove 2 tracks?'), findsOneWidget);
    await press(tester, 'Remove');
    await press(tester, 'Save');

    expect(harness.edits.removed, [
      (running.id, lucky.row, 0),
      (running.id, added.row, 0),
    ]);
  });

  testWidgets('should select everything and move without dragging', (
    tester,
  ) async {
    await openEditor(tester);
    await pick(tester, added);

    await chooseMore(tester, 'Move up');
    expect(orderOf(tester), [lucky.title, added.title, give.title]);
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains('“${added.title}” is now number 2 of 3.'),
    );
    await chooseMore(tester, 'Move down');
    expect(orderOf(tester), [lucky.title, give.title, added.title]);

    await chooseMore(tester, 'Select all');
    expect(find.text('3 tracks selected'), findsOneWidget);
  });

  testWidgets('should select and move with the keyboard', (tester) async {
    await openEditor(tester);
    Focus.of(tester.element(find.text(lucky.title))).requestFocus();
    await tester.pumpAndSettle();

    await pressKeys(
      tester,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.arrowDown,
    );
    expect(find.text('2 tracks selected'), findsOneWidget);
    await pressKeys(
      tester,
      LogicalKeyboardKey.altLeft,
      LogicalKeyboardKey.arrowDown,
    );
    expect(orderOf(tester), [added.title, lucky.title, give.title]);
    // La ligne suivante a pris le focus : elle continue la sélection.
    await pressKeys(
      tester,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.arrowUp,
    );
    await pressKeys(
      tester,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.arrowUp,
    );
    expect(find.text('3 tracks selected'), findsOneWidget);
  });

  testWidgets('should ask before going back with unsaved changes', (
    tester,
  ) async {
    await openEditor(tester, overLibrary: true);

    await dragRow(tester, 0, 300);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard your changes?'), findsOneWidget);
    await press(tester, 'Discard');
    expect(find.byType(Checkbox), findsNothing);
    expect(orderOf(tester), [lucky.title, give.title, added.title]);

    // Sans changement, revenir ferme seulement le mode édition.
    await press(tester, 'Edit tracks');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsNothing);
    expect(find.text('Shuffle'), findsOneWidget);
  });

  testWidgets('should not edit the tracks of a playlist out of the library', (
    tester,
  ) async {
    final harness = editorHarness()
      ..library.kept = Library(syncedAt: syncedAt, playlists: [party]);
    await harness.pump(tester);

    expect(find.text('Edit tracks'), findsNothing);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should be accessible, wide or narrow ($name)', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (width, scale) in [(800.0, 1.0), (400.0, 1.0), (400.0, 2.0)]) {
        await openEditor(tester, width: width, textScale: scale, theme: theme);
        await chooseMore(tester, 'Select all');
        await expectAccessible(tester);
        expect(
          tester.getSemantics(find.text(lucky.title)),
          isSemantics(
            hasCheckedState: true,
            isChecked: true,
            hasTapAction: true,
          ),
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
      handle.dispose();
    });
  }
}
