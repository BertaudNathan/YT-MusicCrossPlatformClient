import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/saved_items.dart';

import '../application/library_fakes.dart';
import '../library_samples.dart';
import 'library_page_harness.dart';

FakeLibraryRepository _kept() =>
    FakeLibraryRepository(kept: sampleLibrary, next: Success(sampleLibrary));

/// Enregistré avant [savedAlbum] : plus bas dans l'ordre récent, mais
/// premier de A à Z ; son artiste vient après Daft Punk.
final SavedItem _alive = SavedItem(
  id: libraryIdOf(LibraryItemKind.album, 'MPREb_alive2007'),
  title: 'alive 2007',
  subtitle: 'Zebra',
  savedAt: savedAlbum.savedAt.subtract(const Duration(days: 1)),
);

Future<void> _openTab(WidgetTester tester, String tab) async {
  await tester.tap(find.widgetWithText(Tab, tab));
  await tester.pumpAndSettle();
}

Future<void> _filter(WidgetTester tester, String text) async {
  await tester.enterText(
    find.widgetWithText(TextField, 'Filter the library'),
    text,
  );
  await tester.pumpAndSettle();
}

Future<void> _sort(WidgetTester tester, String current, String order) async {
  await tester.tap(find.byTooltip('Sort: $current'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(order).last);
  await tester.pumpAndSettle();
}

/// Titres [titles] de haut en bas ?
void _expectInOrder(WidgetTester tester, List<String> titles) {
  final tops = [for (final t in titles) tester.getTopLeft(find.text(t)).dy];
  expect(tops, [...tops]..sort(), reason: '$titles from top to bottom');
}

void main() {
  group('LibraryPage filter', () {
    testWidgets('should keep the playlists that match, until cleared', (
      tester,
    ) async {
      await LibraryPageHarness(_kept()).pump(tester);

      await _filter(tester, 'SOIREE');
      expect(find.text('Soirée'), findsOneWidget);
      expect(find.text('Pour courir'), findsNothing);

      await tester.tap(find.byTooltip('Clear the text'));
      await tester.pumpAndSettle();
      expect(find.text('Pour courir'), findsOneWidget);
    });

    testWidgets('should filter every tab, and play what it shows', (
      tester,
    ) async {
      final page = LibraryPageHarness(_kept());
      await page.pump(tester, saving: [savedAlbum]);
      await _filter(tester, 'give life');

      await _openTab(tester, 'Liked songs');
      expect(find.text('Get Lucky'), findsNothing);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      expect(page.playerOf(tester).queue?.tracks.map((t) => t.title), [
        'Give Life Back to Music',
      ]);

      await _openTab(tester, 'Albums');
      expect(find.text('Nothing matches “give life”.'), findsOneWidget);
    });

    testWidgets('should find a liked song by its artist', (tester) async {
      await LibraryPageHarness(_kept()).pump(tester);
      await _filter(tester, 'daft');
      await _openTab(tester, 'Liked songs');

      expect(find.text('Get Lucky'), findsOneWidget);
      expect(find.text('Give Life Back to Music'), findsNothing);
    });
  });

  group('LibraryPage sort', () {
    testWidgets('should sort the albums by title, then by artist', (
      tester,
    ) async {
      await LibraryPageHarness(_kept())
          .pump(tester, saving: [_alive, savedAlbum]);
      await _openTab(tester, 'Albums');
      _expectInOrder(tester, ['Random Access Memories', 'alive 2007']);

      await _sort(tester, 'Most recent', 'Title, A to Z');
      _expectInOrder(tester, ['alive 2007', 'Random Access Memories']);

      await _sort(tester, 'Title, A to Z', 'Artist, A to Z');
      _expectInOrder(tester, ['Random Access Memories', 'alive 2007']);
    });

    testWidgets('should sort each tab apart, playlists without artist', (
      tester,
    ) async {
      await LibraryPageHarness(_kept()).pump(tester, saving: [savedAlbum]);
      await tester.tap(find.byTooltip('Sort: Most recent'));
      await tester.pumpAndSettle();
      expect(find.text('Artist, A to Z'), findsNothing);
      await tester.tap(find.text('Title, A to Z').last);
      await tester.pumpAndSettle();

      await _openTab(tester, 'Albums');
      expect(find.byTooltip('Sort: Most recent'), findsOneWidget);
      await _openTab(tester, 'Playlists');
      expect(find.byTooltip('Sort: Title, A to Z'), findsOneWidget);
    });

    testWidgets('should speak French', (tester) async {
      await LibraryPageHarness(_kept())
          .pump(tester, locale: const Locale('fr'));

      expect(
        find.widgetWithText(TextField, 'Filtrer la bibliothèque'),
        findsOneWidget,
      );
      expect(find.byTooltip('Trier : Plus récents'), findsOneWidget);
    });
  });
}
