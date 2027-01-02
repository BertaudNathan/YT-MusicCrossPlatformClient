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
    final style = _filledStyle(Theme.of(context).colorScheme);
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
        style: style,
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

  /// Couleur d'un pictogramme sur un fond plein ou d'une corbeille : dans une
  /// barre du haut, celle de la barre la remplacerait, illisible. `null` :
  /// celles du thème.
  ButtonStyle? _filledStyle(ColorScheme colors) => switch (variant) {
    AppButtonVariant.primary => _inked(colors.onPrimary, colors),
    AppButtonVariant.tonal => _inked(colors.onSecondaryContainer, colors),
    AppButtonVariant.danger => IconButton.styleFrom(
      backgroundColor: colors.errorContainer,
      foregroundColor: colors.onErrorContainer,
    ),
    AppButtonVariant.dangerText => IconButton.styleFrom(
      foregroundColor: colors.errorContainer,
    ),
    _ => null,
  };

  /// Un bouton désactivé garde les couleurs atténuées de Material.
  static ButtonStyle _inked(Color ink, ColorScheme colors) =>
      IconButton.styleFrom(
        foregroundColor: ink,
        disabledForegroundColor: colors.onSurface.withValues(alpha: 0.38),
      );
}
