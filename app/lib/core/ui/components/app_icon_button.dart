import 'package:material_ui/material_ui.dart';

/// Bouton icône. Le [label] sert d'infobulle et de nom lu par les lecteurs
/// d'écran ; la cible tactile minimale (48 dp) vient du thème.
class AppIconButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;

  /// `null` désactive le bouton.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(icon: Icon(icon), tooltip: label, onPressed: onPressed);
  }
}
