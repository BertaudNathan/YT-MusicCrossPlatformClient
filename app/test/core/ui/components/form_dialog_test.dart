import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/form_dialog.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

import 'component_harness.dart';

final class _Host {
  Object? answer = 'not closed';

  Future<void> open(WidgetTester tester, {ThemeData? theme}) async {
    await pumpComponent(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => answer = await showFormDialog<String>(
            context,
            title: 'New playlist',
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).pop('done'),
              child: const Text('Done'),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
      theme: theme,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }
}

void _onScreen(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('showFormDialog', () {
    testWidgets('should show its title as a heading, and its content', (
      tester,
    ) async {
      await _Host().open(tester);

      expect(find.text('Done'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('New playlist')),
        isSemantics(label: 'New playlist', isHeader: true),
      );
    });

    testWidgets('should close on a tap outside of it', (tester) async {
      _onScreen(tester, const Size(1200, 900));
      final host = _Host();
      await host.open(tester);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.text('Done'), findsNothing);
      expect(host.answer, isNull);
    });

    testWidgets('should close with its close button or Escape', (tester) async {
      final host = _Host();
      await host.open(tester);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsNothing);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsNothing);
    });

    testWidgets('should give back what its content answers', (tester) async {
      final host = _Host();
      await host.open(tester);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(host.answer, 'done');
    });

    testWidgets('should stay readable on a wide screen', (tester) async {
      _onScreen(tester, const Size(1600, 900));
      await _Host().open(tester);

      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text('New playlist'),
                matching: find.byType(Row),
              ),
            )
            .width,
        lessThanOrEqualTo(AppSizes.dialogMaxWidth),
      );
    });

    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('should meet the accessibility rules ($name)', (
        tester,
      ) async {
        await _Host().open(tester, theme: theme);

        await expectAccessibleComponent(tester);
      });
    }
  });
}
