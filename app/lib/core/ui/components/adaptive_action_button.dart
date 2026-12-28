import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Action d'une page (composants.md) : un vrai bouton, pictogramme et texte
/// quand l'écran a la place, réduit à son pictogramme sinon, qui garde
/// [label] en info-bulle et pour les lecteurs d'écran. Des actions voisines
/// changent ensemble : toutes suivent la largeur de l'écran.
class AdaptiveActionButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.tonal,
    super.key,
  });

  final IconData icon;
  final String label;

  /// `null` désactive le bouton.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) => _roomy(context)
      ? AppButton(
          icon: icon,
          label: label,
          onPressed: onPressed,
          variant: variant,
        )
      : AppIconButton(
          icon: icon,
          label: label,
          onPressed: onPressed,
          variant: variant,
        );

  /// Au moins [AppSizes.compactWidth], à la taille du texte choisie : agrandi,
  /// il prend la place d'un écran plus large.
  static bool _roomy(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final words = MediaQuery.textScalerOf(context).scale(AppSizes.compactWidth);
    return width >= words;
  }
}
