import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';

import 'component_harness.dart';

Future<int Function()> _pump(
  WidgetTester tester,
  double width, {
  AppButtonVariant variant = AppButtonVariant.tonal,
  double textScale = 1,
  ThemeData? theme,
}) async {
  tester.view
    ..physicalSize = Size(width, 800)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  var taps = 0;
  await pumpComponent(
    tester,
    AdaptiveActionButton(
      icon: Icons.add,
      label: 'Create a playlist',
      onPressed: () => taps++,
      variant: variant,
    ),
    theme: theme,
  );
  return () => taps;
}

void main() {
  group('AdaptiveActionButton', () {
    testWidgets('should show its icon and its words when there is room', (
      tester,
    ) async {
      final taps = await _pump(tester, 1000);

      await tester.tap(find.text('Create a playlist'));

      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(taps(), 1);
    });

    testWidgets('should become its icon, labelled, on a narrow screen', (
      tester,
    ) async {
      final taps = await _pump(tester, 400);

      await tester.tap(find.byIcon(Icons.add));

      expect(find.text('Create a playlist'), findsNothing);
      expect(find.byTooltip('Create a playlist'), findsOneWidget);
      expect(taps(), 1);
    });

    testWidgets('should become its icon when enlarged words take the room', (
      tester,
    ) async {
      await _pump(tester, 1000, textScale: 2);

      expect(find.text('Create a playlist'), findsNothing);
      expect(find.byTooltip('Create a playlist'), findsOneWidget);
    });

    for (final on in [true, false]) {
      testWidgets('should tell a switch ${on ? 'on' : 'off'}', (tester) async {
        final handle = tester.ensureSemantics();
        for (final theme in [AppTheme.light(), AppTheme.dark()]) {
          await pumpComponent(
            tester,
            AdaptiveActionButton(
              icon: Icons.shuffle,
              label: 'Shuffle',
              toggled: on,
              onPressed: () {},
            ),
            theme: theme,
          );

          expect(
            tester.getSemantics(find.text('Shuffle')),
            isSemantics(
              label: 'Shuffle',
              isButton: true,
              hasToggledState: true,
              isToggled: on,
              hasTapAction: true,
            ),
          );
          await expectAccessibleComponent(tester);
        }
        handle.dispose();
      });
    }

    for (final variant in AppButtonVariant.values) {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        testWidgets('should be accessible at any width '
            '(${variant.name}, ${theme.brightness.name})', (tester) async {
          for (final width in [400.0, 1000.0]) {
            await _pump(tester, width, variant: variant, theme: theme);
            await expectAccessibleComponent(tester);
          }
        });
      }
    }
  });
}
