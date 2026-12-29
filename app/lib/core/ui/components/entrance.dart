import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_durations.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Fait entrer [child] une seule fois : il apparaît en montant et en
/// grandissant. Les éléments d'une même page entrent l'un après l'autre,
/// selon [order]. Sans animation si l'utilisateur les réduit.
class Entrance extends StatelessWidget {
  const new({required this.child, this.order = 0, super.key});

  final Widget child;

  /// Rang d'arrivée, à partir de 0.
  final int order;

  /// Taille au départ, par rapport à la taille finale.
  static const _startScale = 0.85;

  @override
  Widget build(BuildContext context) {
    final wait = AppDurations.stagger * order;
    final total = wait + AppDurations.entrance;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.of(context, total),
      curve: Interval(
        wait.inMilliseconds / total.inMilliseconds,
        1,
        curve: Curves.easeOutCubic,
      ),
      builder: (context, progress, child) => Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, AppSizes.spaceXl * (1 - progress)),
          child: Transform.scale(
            scale: _startScale + (1 - _startScale) * progress,
            child: child,
          ),
        ),
      ),
      child: child,
    );
  }
}
