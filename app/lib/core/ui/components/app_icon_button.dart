import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';

/// Bouton icône. Le [label] sert d'infobulle et de nom lu par les lecteurs
/// d'écran ; la cible tactile minimale (48 dp) vient du thème.
class AppIconButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.text,
    super.key,
  });

  final IconData icon;
  final String label;

  /// `null` désactive le bouton.
  final VoidCallback? onPressed;

  /// Même importance visuelle qu'un [AppButton] ; sans fond par défaut.
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(this.icon);
    final style = _dangerStyle(Theme.of(context).colorScheme);
    return switch (variant) {
      AppButtonVariant.primary || AppButtonVariant.danger => IconButton.filled(
        icon: icon,
        tooltip: label,
        onPressed: onPressed,
        style: style,
      ),
      AppButtonVariant.tonal => IconButton.filledTonal(
        icon: icon,
        tooltip: label,
        onPressed: onPressed,
      ),
      AppButtonVariant.secondary => IconButton.outlined(
        icon: icon,
        tooltip: label,
        onPressed: onPressed,
      ),
      AppButtonVariant.text || AppButtonVariant.dangerText => IconButton(
        icon: icon,
        tooltip: label,
        onPressed: onPressed,
        style: style,
      ),
    };
  }

  /// Couleurs d'une corbeille ; `null` : celles du thème.
  ButtonStyle? _dangerStyle(ColorScheme colors) => switch (variant) {
    AppButtonVariant.danger => IconButton.styleFrom(
      backgroundColor: colors.errorContainer,
      foregroundColor: colors.onErrorContainer,
    ),
    AppButtonVariant.dangerText => IconButton.styleFrom(
      foregroundColor: colors.errorContainer,
    ),
    _ => null,
  };
}
