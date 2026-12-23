import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';

import 'component_harness.dart';

Future<int Function()> _pump(WidgetTester tester, double width) async {
  tester.view
    ..physicalSize = Size(width, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  var taps = 0;
  await pumpComponent(
    tester,
    AdaptiveActionButton(
      icon: Icons.add,
      label: 'Create a playlist',
      onPressed: () => taps++,
    ),
  );
  return () => taps;
}

void main() {
  group('AdaptiveActionButton', () {
    testWidgets('should spell its action out when there is room', (
      tester,
    ) async {
      final taps = await _pump(tester, 1000);

      await tester.tap(find.text('Create a playlist'));

      expect(find.byIcon(Icons.add), findsNothing);
      expect(taps(), 1);
      await expectAccessibleComponent(tester);
    });

    testWidgets('should become its icon, labelled, on a narrow screen', (
      tester,
    ) async {
      final taps = await _pump(tester, 400);

      await tester.tap(find.byIcon(Icons.add));

      expect(find.text('Create a playlist'), findsNothing);
      expect(find.byTooltip('Create a playlist'), findsOneWidget);
      expect(taps(), 1);
      await expectAccessibleComponent(tester);
    });
  });
}
