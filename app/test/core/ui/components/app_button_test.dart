import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

Future<void> _pumpButton(WidgetTester tester, VoidCallback? onPressed) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Center(
          child: AppButton(label: 'Play', onPressed: onPressed),
        ),
      ),
    ),
  );
}

Future<void> _pumpSecondary(
  WidgetTester tester,
  VoidCallback onPressed, {
  AppButtonVariant variant = AppButtonVariant.secondary,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Center(
          child: AppButton(
            label: 'Copy',
            onPressed: onPressed,
            variant: variant,
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('AppButton', () {
    testWidgets('should call onPressed when tapped', (tester) async {
      var taps = 0;
      await _pumpButton(tester, () => taps++);

      await tester.tap(find.byType(AppButton));

      expect(taps, 1);
    });

    testWidgets('should be announced disabled without an action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpButton(tester, null);

      expect(
        tester.getSemantics(find.byType(AppButton)),
        isSemantics(label: 'Play', isButton: true, hasEnabledState: true),
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
        isFalse,
      );
      handle.dispose();
    });

    testWidgets('should be at least the minimum tap target size', (
      tester,
    ) async {
      await _pumpButton(tester, () {});

      final size = tester.getSize(find.byType(AppButton));

      expect(size.width, greaterThanOrEqualTo(AppSizes.minTapTarget));
      expect(size.height, greaterThanOrEqualTo(AppSizes.minTapTarget));
    });

    testWidgets('should expose its label as an accessible button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpButton(tester, () {});

      expect(
        tester.getSemantics(find.byType(AppButton)),
        matchesSemantics(
          label: 'Play',
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });
    testWidgets('should render the secondary variant as an outlined button', (
      tester,
    ) async {
      var taps = 0;
      await _pumpSecondary(tester, () => taps++);

      await tester.tap(find.byType(OutlinedButton));

      expect(taps, 1);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('should give the secondary variant the minimum tap target', (
      tester,
    ) async {
      await _pumpSecondary(tester, () {});

      final size = tester.getSize(find.byType(OutlinedButton));

      expect(size.height, greaterThanOrEqualTo(AppSizes.minTapTarget));
      expect(size.width, greaterThanOrEqualTo(AppSizes.minTapTarget));
    });

    testWidgets('should render the text variant as a link-like button', (
      tester,
    ) async {
      var taps = 0;
      await _pumpSecondary(
        tester,
        () => taps++,
        variant: AppButtonVariant.text,
      );

      await tester.tap(find.byType(TextButton));

      expect(taps, 1);
      final size = tester.getSize(find.byType(TextButton));
      expect(size.height, greaterThanOrEqualTo(AppSizes.minTapTarget));
      expect(size.width, greaterThanOrEqualTo(AppSizes.minTapTarget));
    });
  });
}
