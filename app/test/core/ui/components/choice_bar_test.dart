import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/choice_bar.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';

Future<List<int>> _pump(WidgetTester tester, {double textScale = 1}) async {
  final chosen = <int>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: ChoiceBar<int>(
            label: 'Year',
            choices: const [2026, 2025],
            labelOf: (year) => '$year',
            selected: 2026,
            onSelected: chosen.add,
          ),
        ),
      ),
    ),
  );
  return chosen;
}

void main() {
  group('ChoiceBar', () {
    testWidgets('should announce the selected choice', (tester) async {
      await _pump(tester);

      expect(
        tester.getSemantics(find.text('2026')),
        isSemantics(isSelected: true, isButton: true),
      );
      expect(
        tester.getSemantics(find.text('2025')),
        isSemantics(isSelected: false),
      );
      expect(find.bySemanticsLabel('Year'), findsOneWidget);
    });

    testWidgets('should tell what is chosen', (tester) async {
      final chosen = await _pump(tester);

      await tester.tap(find.text('2025'));

      expect(chosen, [2025]);
    });

    testWidgets('should be accessible, even with large text', (tester) async {
      await _pump(tester, textScale: 2);

      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  });
}
