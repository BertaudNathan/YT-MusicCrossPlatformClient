import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Une action d'un [ActionsMenuButton].
@immutable
final class MenuAction {
  const new({
    required this.label,
    required this.icon,
    required this.onSelected,
    this.enabled = true,
  });

  final String label;
  final IconData icon;
  final VoidCallback onSelected;

  /// Faux : montrée, mais impossible pour l'instant.
  final bool enabled;
}

/// Bouton « ⋮ » qui ouvre un menu d'actions, au doigt comme au clavier. Le
/// [label] sert d'infobulle et de nom lu par les lecteurs d'écran : il dit
/// sur quoi portent les actions.
class ActionsMenuButton extends StatelessWidget {
  const new({required this.label, required this.actions, super.key});

  final String label;
  final List<MenuAction> actions;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      tooltip: label,
      icon: const Icon(Icons.more_vert),
      onSelected: (index) => actions[index].onSelected(),
      itemBuilder: (context) => [
        for (var i = 0; i < actions.length; i++)
          PopupMenuItem<int>(
            value: i,
            enabled: actions[i].enabled,
            child: Row(
              spacing: AppSizes.spaceMd,
              children: [
                // Décoratif : le libellé porte l'action.
                ExcludeSemantics(child: Icon(actions[i].icon)),
                Flexible(child: Text(actions[i].label)),
              ],
            ),
          ),
      ],
    );
  }
}
