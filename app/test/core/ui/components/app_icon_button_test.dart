import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

Future<void> _pump(WidgetTester tester, VoidCallback onPressed) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Center(
          child: AppIconButton(
            icon: Icons.logout,
            label: 'Sign out',
            onPressed: onPressed,
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('AppIconButton', () {
    testWidgets('should call onPressed when tapped', (tester) async {
      var taps = 0;
      await _pump(tester, () => taps++);

      await tester.tap(find.byType(AppIconButton));

      expect(taps, 1);
    });

    testWidgets('should be at least the minimum tap target size', (
      tester,
    ) async {
      await _pump(tester, () {});

      final size = tester.getSize(find.byType(AppIconButton));

      expect(size.width, greaterThanOrEqualTo(AppSizes.minTapTarget));
      expect(size.height, greaterThanOrEqualTo(AppSizes.minTapTarget));
    });

    testWidgets('should give screen readers its label and a tooltip', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, () {});

      expect(
        tester.getSemantics(find.byType(IconButton)),
        matchesSemantics(
          tooltip: 'Sign out',
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });
}
