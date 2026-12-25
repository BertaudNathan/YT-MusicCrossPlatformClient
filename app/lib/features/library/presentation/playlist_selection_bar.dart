import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Barre au bas d'une playlist en cours d'édition : [status], puis valider,
/// annuler, retirer la sélection et, dans un menu, [more].
class PlaylistSelectionBar extends StatelessWidget {
  const new({
    required this.status,
    required this.onSave,
    required this.onCancel,
    required this.onRemove,
    required this.more,
    super.key,
  });

  /// Nombre de titres choisis ou effet de la dernière action, annoncé à
  /// chaque changement.
  final String status;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  /// `null` si aucun titre n'est choisi.
  final VoidCallback? onRemove;
  final List<MenuAction> more;

  @override
  Widget build(BuildContext context) => Card(
    elevation: AppSizes.elevationRaised,
    margin: const EdgeInsets.all(AppSizes.spaceSm),
    child: Padding(
      padding: const EdgeInsets.all(AppSizes.spaceSm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.spaceSm,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(status, textAlign: TextAlign.center),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSizes.spaceSm,
            runSpacing: AppSizes.spaceSm,
            children: _buttons(context),
          ),
        ],
      ),
    ),
  );

  List<Widget> _buttons(BuildContext context) {
    final l10n = context.l10n;
    return [
      AdaptiveActionButton(
        icon: Icons.check,
        label: l10n.playlistArrangeSave,
        onPressed: onSave,
        variant: AppButtonVariant.primary,
      ),
      AdaptiveActionButton(
        icon: Icons.close,
        label: l10n.commonCancel,
        onPressed: onCancel,
        variant: AppButtonVariant.secondary,
      ),
      AdaptiveActionButton(
        icon: Icons.delete_outline,
        label: l10n.playlistRemoveSelection,
        onPressed: onRemove,
        variant: AppButtonVariant.danger,
      ),
      ActionsMenuButton(label: l10n.playlistSelectionActions, actions: more),
    ];
  }
}
