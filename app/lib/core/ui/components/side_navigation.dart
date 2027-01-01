import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Vrai si l'écran a la place d'une barre latérale : ordinateur, tablette
/// couchée. Les pages y retirent les actions que la barre offre déjà.
bool hasSideNavigation(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.width >= AppSizes.expandedWidth &&
      size.height >= AppSizes.shortHeight;
}

/// Barre de navigation au début de la ligne, sur un écran large : les
/// [destinations] de l'app, une [action], puis les [entries]. Tout défile
/// ensemble : rien n'est perdu dans une fenêtre basse ou avec un grand texte.
class SideNavigation extends StatelessWidget {
  const new({
    required this.destinations,
    required this.action,
    required this.entries,
    super.key,
  });

  final List<Widget> destinations;
  final Widget action;
  final List<Widget> entries;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: context.l10n.sideNavigationLabel,
    child: FocusTraversalGroup(
      child: SizedBox(
        width: AppSizes.sideNavigationWidth,
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainer,
          child: SafeArea(
            bottom: false,
            child: CustomScrollView(slivers: _slivers()),
          ),
        ),
      ),
    ),
  );

  List<Widget> _slivers() => [
    SliverPadding(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: AppSizes.spaceSm,
      ),
      sliver: SliverList.list(children: destinations),
    ),
    const SliverToBoxAdapter(child: Divider()),
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
        child: action,
      ),
    ),
    SliverList.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) => entries[index],
    ),
  ];
}

/// Ligne de la barre latérale : une page de l'app, avec son [icon], ou une
/// playlist, avec un [subtitle]. [selected] : c'est la page affichée.
class SideNavigationTile extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onOpen,
    this.icon,
    this.subtitle,
    super.key,
  });

  final String label;
  final bool selected;

  /// `null` : rien à ouvrir pour l'instant.
  final VoidCallback? onOpen;
  final IconData? icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final detail = subtitle;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSizes.spaceSm,
      ),
      child: MergeSemantics(
        child: ListTile(
          selected: selected,
          selectedColor: colors.onSecondaryContainer,
          selectedTileColor: colors.secondaryContainer,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusMd)),
          ),
          leading: icon == null ? null : Icon(icon),
          title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: detail == null
              ? null
              : Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: onOpen,
        ),
      ),
    );
  }
}
