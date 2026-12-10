import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';

final class _Host {
  bool? answer;

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => answer = await showConfirmDialog(
              context,
              title: 'Sign out?',
              message: 'Your session is removed from this device.',
              confirmLabel: 'Sign out',
              cancelLabel: 'Cancel',
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );

  Future<void> open(WidgetTester tester) async {
    await pump(tester);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }
}

void main() {
  group('showConfirmDialog', () {
    testWidgets('should show the title and message', (tester) async {
      await _Host().open(tester);

      expect(find.text('Sign out?'), findsOneWidget);
      expect(
        find.text('Your session is removed from this device.'),
        findsOneWidget,
      );
    });

    testWidgets('should answer true when confirmed', (tester) async {
      final host = _Host();
      await host.open(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();

      expect(host.answer, isTrue);
      expect(find.text('Sign out?'), findsNothing);
    });

    testWidgets('should answer false when cancelled', (tester) async {
      final host = _Host();
      await host.open(tester);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(host.answer, isFalse);
    });

    testWidgets('should answer false when dismissed outside', (tester) async {
      final host = _Host();
      await host.open(tester);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(host.answer, isFalse);
    });

    testWidgets('should meet accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _Host().open(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}
