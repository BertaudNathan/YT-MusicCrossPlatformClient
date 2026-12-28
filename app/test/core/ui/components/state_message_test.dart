import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';

Future<void> _pump(WidgetTester tester, StateMessage message) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: message),
      ),
    );

void main() {
  testWidgets('should show the message and its detail', (tester) async {
    await _pump(
      tester,
      const StateMessage(
        icon: Icons.search_off,
        message: 'No results',
        detail: 'Check the spelling.',
      ),
    );

    expect(find.text('No results'), findsOneWidget);
    expect(find.text('Check the spelling.'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);
  });

  testWidgets('should offer its action', (tester) async {
    var retries = 0;
    await _pump(
      tester,
      StateMessage(
        icon: Icons.cloud_off,
        message: 'Offline',
        actionLabel: 'Try again',
        onAction: () => retries++,
      ),
    );

    await tester.tap(find.text('Try again'));

    expect(retries, 1);
  });

  testWidgets('should meet accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      StateMessage(
        icon: Icons.cloud_off,
        message: 'Offline',
        actionLabel: 'Try again',
        onAction: () {},
      ),
    );

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
