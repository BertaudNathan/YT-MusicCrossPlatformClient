import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

/// Un titre de la file d'attente : le toucher le lit ; son menu et les
/// actions du lecteur d'écran le montent, le descendent ou le retirent, en
/// plus du glisser-déposer de la liste (US-QUEUE-03).
class QueueTrackTile extends StatelessWidget {
  const new({
    required this.title,
    required this.credits,
    required this.artwork,
    this.onTap,
    this.onMoveUp,
    this.onMoveDown,
    this.onRemove,
    this.pageActions = const [],
    super.key,
  });

  final String title;

  /// Artistes et album, liés à leur page.
  final List<List<CreditLink>> credits;
  final Uri? artwork;
  final VoidCallback? onTap;

  /// `null` au premier rang : l'action n'est pas proposée.
  final VoidCallback? onMoveUp;

  /// `null` au dernier rang.
  final VoidCallback? onMoveDown;

  /// `null` pour le titre en cours.
  final VoidCallback? onRemove;

  /// « Ajouter à une playlist », « Voir l'album »…, à la suite des autres
  /// actions.
  final List<MenuAction> pageActions;

  @override
  Widget build(BuildContext context) {
    final actions = [..._actions(context), ...pageActions];
    return Semantics(
      customSemanticsActions: {
        for (final action in actions)
          CustomSemanticsAction(label: action.label): action.onSelected,
      },
      child: ListTile(
        onTap: onTap,
        leading: ArtworkImage(uri: artwork, placeholder: Icons.music_note),
        title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: CreditsText(credits),
        trailing: actions.isEmpty
            ? null
            : ActionsMenuButton(
                label: context.l10n.queueTrackActions(title),
                actions: actions,
              ),
      ),
    );
  }

  List<MenuAction> _actions(BuildContext context) {
    final l10n = context.l10n;
    return [
      if (onMoveUp case final up?)
        MenuAction(
          label: l10n.queueMoveUp,
          icon: Icons.arrow_upward,
          onSelected: up,
        ),
      if (onMoveDown case final down?)
        MenuAction(
          label: l10n.queueMoveDown,
          icon: Icons.arrow_downward,
          onSelected: down,
        ),
      if (onRemove case final remove?)
        MenuAction(
          label: l10n.queueRemove,
          icon: Icons.remove_circle_outline,
          onSelected: remove,
        ),
    ];
  }
}
