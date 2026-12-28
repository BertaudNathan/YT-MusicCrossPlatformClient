import 'package:material_ui/material_ui.dart';

/// Importance visuelle d'un [AppButton].
enum AppButtonVariant {
  /// Action principale de l'écran (bouton plein).
  primary,

  /// Action à côté de la principale (bouton plein, teinte douce).
  tonal,

  /// Action secondaire (bouton contour).
  secondary,

  /// Lien discret, sans fond ni contour (pages légales, aide).
  text,

  /// Corbeille : supprime ou retire (bouton plein, rouge vif).
  danger,

  /// Corbeille répétée à chaque ligne d'une liste : rouge vif, sans fond.
  dangerText,
}

/// Bouton d'action. La taille minimale (48 dp) et les couleurs viennent du
/// thème ; le libellé sert aussi de label au lecteur d'écran.
class AppButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    super.key,
  });

  final String label;

  /// Pictogramme devant le libellé, décoratif.
  final IconData? icon;

  /// `null` désactive le bouton, annoncé comme tel.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final child = Text(label, textAlign: TextAlign.center);
    final icon = this.icon == null ? null : Icon(this.icon);
    final style = _dangerStyle(Theme.of(context).colorScheme);
    return switch (variant) {
      AppButtonVariant.primary || AppButtonVariant.danger => FilledButton.icon(
        onPressed: onPressed,
        icon: icon,
        label: child,
        style: style,
      ),
      AppButtonVariant.tonal => FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: icon,
        label: child,
      ),
      AppButtonVariant.secondary => OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon,
        label: child,
      ),
      AppButtonVariant.text || AppButtonVariant.dangerText => TextButton.icon(
        onPressed: onPressed,
        icon: icon,
        label: child,
        style: style,
      ),
    };
  }

  /// Couleurs d'une corbeille ; `null` : celles du thème.
  ButtonStyle? _dangerStyle(ColorScheme colors) => switch (variant) {
    AppButtonVariant.danger => FilledButton.styleFrom(
      backgroundColor: colors.errorContainer,
      foregroundColor: colors.onErrorContainer,
    ),
    AppButtonVariant.dangerText => TextButton.styleFrom(
      foregroundColor: colors.errorContainer,
    ),
    _ => null,
  };
}
