import 'package:material_ui/material_ui.dart';

/// Importance visuelle d'un [AppButton].
enum AppButtonVariant {
  /// Action principale de l'écran (bouton plein).
  primary,

  /// Action secondaire (bouton contour).
  secondary,

  /// Lien discret, sans fond ni contour (pages légales, aide).
  text,
}

/// Bouton d'action. La taille minimale (48 dp) et les couleurs viennent du
/// thème ; le libellé sert aussi de label au lecteur d'écran.
class AppButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    super.key,
  });

  final String label;

  /// `null` désactive le bouton, annoncé comme tel.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final child = Text(label, textAlign: TextAlign.center);
    return switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: onPressed,
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: onPressed,
        child: child,
      ),
      AppButtonVariant.text => TextButton(onPressed: onPressed, child: child),
    };
  }
}
