import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../application/search_fakes.dart';
import 'search_page_harness.dart';

Finder _chip(String text) => find.widgetWithText(ActionChip, text);

void main() {
  testWidgets('should suggest searches while typing', (tester) async {
    final page = SearchPageHarness();
    await page.recent.remember(queryOf('Daft Punk Alive'));
    await page.pump(tester);

    await tester.enterText(find.byType(TextField), 'daf');
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    expect(_chip('Daft Punk Alive'), findsOneWidget);
    expect(_chip('daft punk get lucky'), findsOneWidget);
    expect(page.catalog.suggested, [('daf', 'en')]);
  });

  testWidgets('should search for a chosen suggestion and remember it', (
    tester,
  ) async {
    final page = SearchPageHarness();
    await page.pump(tester);
    await tester.enterText(find.byType(TextField), 'daf');
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    await tester.tap(_chip('daft punk get lucky'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'daft punk get lucky'), findsOne);
    expect(page.catalog.searches.last.$1, 'daft punk get lucky');
    expect(await recentOf(tester, page), ['daft punk get lucky']);
    expect(find.byType(ActionChip), findsNothing);
  });

  testWidgets('should drop the suggestions once the field is cleared', (
    tester,
  ) async {
    await SearchPageHarness().pump(tester);
    await tester.enterText(find.byType(TextField), 'daf');
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    await tester.tap(find.byTooltip('Clear the text'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    expect(find.byType(ActionChip), findsNothing);
  });
}
