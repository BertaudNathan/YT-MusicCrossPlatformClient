import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'search_page_harness.dart';

/// Résultats affichés, saisie en cours : le clavier tactile est ouvert.
Future<SearchPageHarness> _typing(WidgetTester tester) async {
  final page = SearchPageHarness();
  await page.pump(tester);
  await searchFor(tester, 'daft punk');
  await tester.showKeyboard(find.byType(TextField));
  expect(tester.testTextInput.isVisible, isTrue);
  return page;
}

void main() {
  group('Touch keyboard', () {
    testWidgets('should close when a result is played', (tester) async {
      await _typing(tester);

      await tester.tap(find.text('Instant Crush'));
      await tester.pumpAndSettle();

      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('should close when a queue action is chosen', (tester) async {
      await _typing(tester);

      await tester.tap(find.byTooltip('More actions for Instant Crush'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to queue'));
      await tester.pumpAndSettle();

      expect(tester.testTextInput.isVisible, isFalse);
    });
  });
}
