import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/split_page.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Actions de l'en-tête d'une page, côte à côte. Dans la colonne d'en-tête
/// d'un écran large : des boutons ronds sans texte, l'action [primary], plus
/// grande, au milieu. Sinon, [primary] d'abord, et chaque bouton choisit de
/// montrer son texte.
class PageActions extends StatelessWidget {
  const new({
    required this.actions,
    this.primary,
    this.alignment = WrapAlignment.center,
    super.key,
  });

  /// Action principale ; `null` : il n'y en a pas ici.
  final Widget? primary;
  final List<Widget> actions;

  /// Côté des boutons hors d'un écran large, où ils sont centrés.
  final WrapAlignment alignment;

  /// Vrai pour un bouton à montrer rond et sans texte.
  static bool isRound(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Round>() != null;

  @override
  Widget build(BuildContext context) {
    if (!SplitPage.isSplit(context)) {
      return _wrap([?primary, ...actions], alignment);
    }
    final middle = actions.length ~/ 2;
    return _Round(
      child: _wrap([
        ...actions.take(middle),
        ?primary,
        ...actions.skip(middle),
      ], WrapAlignment.center),
    );
  }

  static Widget _wrap(List<Widget> children, WrapAlignment alignment) => Wrap(
    alignment: alignment,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSizes.spaceSm,
    runSpacing: AppSizes.spaceSm,
    children: children,
  );
}

class _Round extends InheritedWidget {
  const new({required super.child});

  @override
  bool updateShouldNotify(_Round oldWidget) => false;
}
