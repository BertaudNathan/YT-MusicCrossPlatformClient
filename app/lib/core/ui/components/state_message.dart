import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Message centré pour un état vide ou une erreur, avec une action
/// facultative (« Réessayer »). Le pictogramme est décoratif : le texte
/// porte l'information (jamais la couleur seule).
class StateMessage extends StatelessWidget {
  const new({
    required this.icon,
    required this.message,
    this.detail,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String message;
  final String? detail;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final action = onAction;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(AppSizes.spaceLg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSizes.spaceMd,
            children: [
              _MessageText(icon: icon, message: message, detail: detail),
              if (action != null)
                AppButton(
                  label: actionLabel ?? '',
                  onPressed: action,
                  variant: AppButtonVariant.secondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageText extends StatelessWidget {
  const new({required this.icon, required this.message, this.detail});

  final IconData icon;
  final String message;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      spacing: AppSizes.spaceMd,
      children: [
        ExcludeSemantics(
          child: Icon(
            icon,
            size: AppSizes.spaceXl,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        if (detail case final detail?)
          Text(detail, textAlign: TextAlign.center),
      ],
    );
  }
}
