import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/pull_down_area.dart';
import 'package:ytmusic_client/core/ui/tokens/app_durations.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Contenu et panneau dépliable : à droite du contenu (fin de ligne) sur un
/// écran large ou couché ; sur un téléphone debout, où la largeur manque, il
/// glisse par-dessus le bas du contenu, qui se resserre au-dessus.
/// Fermé, le panneau est hors d'atteinte du toucher, du
/// clavier et des lecteurs d'écran.
class SidePanelLayout extends StatelessWidget {
  const new({
    required this.open,
    required this.body,
    required this.panel,
    this.onFold,
    super.key,
  });

  final bool open;
  final Widget body;
  final Widget panel;

  /// Replie le panneau quand le doigt le tire vers le bas, sur un téléphone.
  final VoidCallback? onFold;

  @override
  Widget build(BuildContext context) {
    final duration = AppDurations.of(context, AppDurations.panel);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide =
            width >= AppSizes.expandedWidth ||
            width >= AppSizes.compactWidth && width > constraints.maxHeight;
        return wide
            ? _beside(AppSizes.sidePanelWidth, duration)
            : _below(context, constraints.maxHeight, duration);
      },
    );
  }

  Widget _beside(double width, Duration duration) => Row(
    children: [
      Expanded(child: body),
      AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        width: open ? width : 0,
        child: ClipRect(
          child: OverflowBox(
            alignment: AlignmentDirectional.centerStart,
            minWidth: width,
            maxWidth: width,
            child: _Panel(open: open, child: panel),
          ),
        ),
      ),
    ],
  );

  /// Le contenu garde la hauteur de ses commandes, la moitié au plus : le
  /// panneau a le reste.
  Widget _below(BuildContext context, double maxHeight, Duration duration) {
    final kept = MediaQuery.textScalerOf(context)
        .scale(AppSizes.coveredBodyHeight);
    final height = maxHeight - math.min(maxHeight / 2, kept);
    return Stack(
      children: [
        Positioned.fill(bottom: open ? height : 0, child: body),
        AnimatedPositionedDirectional(
          duration: duration,
          curve: Curves.easeOutCubic,
          start: 0,
          end: 0,
          bottom: 0,
          height: open ? height : 0,
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.topCenter,
              minHeight: height,
              maxHeight: height,
              child: _Panel(open: open, child: _sheet(context)),
            ),
          ),
        ),
      ],
    );
  }

  // Opaque : il passe par-dessus le contenu en glissant.
  Widget _sheet(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainer,
    borderRadius: const BorderRadius.vertical(
      top: Radius.circular(AppSizes.radiusLg),
    ),
    clipBehavior: Clip.antiAlias,
    child: PullDownArea(onPullDown: onFold, child: panel),
  );
}

class _Panel extends StatelessWidget {
  const new({required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !open,
    child: ExcludeFocus(
      excluding: !open,
      child: ExcludeSemantics(
        excluding: !open,
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: child,
        ),
      ),
    ),
  );
}
