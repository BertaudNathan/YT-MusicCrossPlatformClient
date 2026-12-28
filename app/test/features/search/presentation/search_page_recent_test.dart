import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';

import '../application/search_fakes.dart';

import 'search_page_harness.dart';

void main() {
  group('SearchPage before searching', () {
    testWidgets('should explain what can be searched', (tester) async {
      await SearchPageHarness().pump(tester);

      expect(find.textContaining('Your recent searches stay'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
    });

    testWidgets('should list recent searches, latest first', (tester) async {
      final page = SearchPageHarness();
      await page.recent.remember(queryOf('daft punk'));
      await page.recent.remember(queryOf('stromae'));

      await page.pump(tester);

      expect(find.text('Recent searches'), findsOneWidget);
      final stromae = tester.getTopLeft(find.text('stromae'));
      expect(
        stromae.dy,
        lessThan(tester.getTopLeft(find.text('daft punk')).dy),
      );
    });

    testWidgets('should search again from a recent search', (tester) async {
      final page = SearchPageHarness();
      await page.recent.remember(queryOf('stromae'));
      await page.pump(tester);

      await tester.tap(find.text('stromae'));
      await tester.pumpAndSettle();

      expect(page.catalog.searches, [('stromae', SearchFilter.all, 'en')]);
      expect(find.widgetWithText(TextField, 'stromae'), findsOneWidget);
    });

    testWidgets('should forget one recent search', (tester) async {
      final page = SearchPageHarness();
      await page.recent.remember(queryOf('daft punk'));
      await page.recent.remember(queryOf('stromae'));
      await page.pump(tester);

      await tester.tap(find.byTooltip('Remove “stromae” from recent searches'));
      await tester.pumpAndSettle();

      expect(find.text('stromae'), findsNothing);
      expect(find.text('daft punk'), findsOneWidget);
    });

    testWidgets('should clear every recent search', (tester) async {
      final page = SearchPageHarness();
      await page.recent.remember(queryOf('daft punk'));
      await page.pump(tester);

      await tester.tap(find.text('Clear all'));
      await tester.pumpAndSettle();

      expect(find.text('daft punk'), findsNothing);
      expect(find.textContaining('Your recent searches stay'), findsOneWidget);
    });
  });
}
