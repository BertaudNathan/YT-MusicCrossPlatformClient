import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/page_actions.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Action d'une page (composants.md) : un vrai bouton, pictogramme et texte
/// quand l'écran a la place, réduit à son pictogramme sinon, qui garde
/// [label] en info-bulle et pour les lecteurs d'écran. Des actions voisines
/// changent ensemble : toutes suivent la largeur de l'écran. Rond et sans
/// texte parmi des [PageActions] d'écran large.
class AdaptiveActionButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.tonal,
    this.toggled,
    super.key,
  });

  final IconData icon;
  final String label;

  /// `null` désactive le bouton.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  /// Interrupteur, activé ou non : plein une fois activé, contour sinon, et
  /// son état est lu. `null` : un simple bouton.
  final bool? toggled;

  @override
  Widget build(BuildContext context) => switch (toggled) {
    null => _button(context, variant),
    final on => MergeSemantics(
      child: Semantics(
        toggled: on,
        child: _button(
          context,
          on ? AppButtonVariant.tonal : AppButtonVariant.secondary,
        ),
      ),
    ),
  };

  Widget _button(BuildContext context, AppButtonVariant variant) =>
      PageActions.isRound(context)
      ? _round(Theme.of(context).colorScheme)
      : _roomy(context)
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

  /// Rond de teinte neutre, pour laisser l'action principale ressortir ; une
  /// corbeille y garde son rouge.
  Widget _round(ColorScheme colors) {
    final primary = variant == AppButtonVariant.primary;
    return IconButton.filled(
      icon: Icon(icon),
      tooltip: label,
      onPressed: onPressed,
      style: primary
          ? IconButton.styleFrom(
              fixedSize: const Size.square(AppSizes.primaryAction),
              iconSize: AppSizes.iconLg,
            )
          : toggled ?? false
          ? null
          : IconButton.styleFrom(
              backgroundColor: colors.surfaceContainer,
              foregroundColor: variant == AppButtonVariant.danger
                  ? colors.errorContainer
                  : colors.onSurface,
            ),
    );
  }

  /// Au moins [AppSizes.compactWidth], à la taille du texte choisie : agrandi,
  /// il prend la place d'un écran plus large.
  static bool _roomy(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final words = MediaQuery.textScalerOf(context).scale(AppSizes.compactWidth);
    return width >= words;
  }
}
