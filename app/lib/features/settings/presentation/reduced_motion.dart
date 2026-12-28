import 'package:material_ui/material_ui.dart';

/// Réduit les animations sous [child] quand l'utilisateur l'a [chosen] dans
/// l'app ou le demande au système (US-SETTINGS-03, accessibilite.md) : les
/// durées du design system tombent à zéro et les pages changent sans glisser.
class ReducedMotion extends StatelessWidget {
  const new({required this.chosen, required this.child, super.key});

  final bool chosen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final reduce = chosen || media.disableAnimations;
    if (!reduce) return child;
    return MediaQuery(
      data: media.copyWith(disableAnimations: true),
      child: Theme(
        data: Theme.of(context)
            .copyWith(pageTransitionsTheme: _withoutTransitions),
        child: child,
      ),
    );
  }
}

final _withoutTransitions = PageTransitionsTheme(
  builders: {
    for (final platform in TargetPlatform.values)
      platform: const _NoPageTransition(),
  },
);

/// Changement de page immédiat, sans mouvement.
final class _NoPageTransition extends PageTransitionsBuilder {
  const new();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
