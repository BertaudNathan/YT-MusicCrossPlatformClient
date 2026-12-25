import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/core/ui/tokens/app_palette.dart';

void main() {
  for (final (theme, palette) in [
    (AppTheme.light(), AppPalette.light),
    (AppTheme.dark(), AppPalette.dark),
  ]) {
    testWidgets('should give bins their own red (${palette.name})', (
      tester,
    ) async {
      Widget bin(AppButtonVariant variant) => AppIconButton(
        icon: Icons.delete_outline,
        label: variant.name,
        onPressed: () {},
        variant: variant,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Column(
              children: [
                bin(AppButtonVariant.danger),
                bin(AppButtonVariant.dangerText),
                AppButton(
                  icon: Icons.delete_outline,
                  label: 'Delete',
                  onPressed: () {},
                  variant: AppButtonVariant.danger,
                ),
              ],
            ),
          ),
        ),
      );

      Color? iconOf(Finder button) => IconTheme.of(
        tester.element(
          find.descendant(of: button, matching: find.byType(Icon)),
        ),
      ).color;
      expect(palette.danger, isNot(palette.primary));
      expect(iconOf(find.byTooltip('danger')), palette.onDanger);
      expect(iconOf(find.byTooltip('dangerText')), palette.danger);
      final button = find.byType(FilledButton);
      expect(iconOf(button), palette.onDanger);
      expect(
        tester
            .widget<Material>(
              find.descendant(of: button, matching: find.byType(Material)),
            )
            .color,
        palette.danger,
      );
    });
  }
}
