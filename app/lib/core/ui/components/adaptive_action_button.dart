import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Action d'une barre d'app : écrite en toutes lettres quand l'écran a la
/// place (au moins [AppSizes.compactWidth]), sinon réduite à son
/// pictogramme, qui garde [label] pour les lecteurs d'écran et en info-bulle.
class AdaptiveActionButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final roomy = MediaQuery.sizeOf(context).width >= AppSizes.compactWidth;
    return roomy
        ? AppButton(
            label: label,
            onPressed: onPressed,
            variant: AppButtonVariant.text,
          )
        : AppIconButton(icon: icon, label: label, onPressed: onPressed);
  }
}
