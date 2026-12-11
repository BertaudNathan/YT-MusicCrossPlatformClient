import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_durations.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Contenu et panneau qui se déplie depuis la droite (fin de ligne) : à côté
/// du contenu sur un écran large, par-dessus sur un téléphone. Fermé, le
/// panneau est hors d'atteinte du toucher, du clavier et des lecteurs
/// d'écran.
class SidePanelLayout extends StatelessWidget {
  const new({
    required this.open,
    required this.body,
    required this.panel,
    super.key,
  });

  final bool open;
  final Widget body;
  final Widget panel;

  @override
  Widget build(BuildContext context) {
    final duration = AppDurations.of(context, AppDurations.panel);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppSizes.expandedWidth;
        final width = math.min(
          AppSizes.sidePanelWidth,
          // Sur un téléphone, un bord du contenu reste visible.
          constraints.maxWidth - AppSizes.minTapTarget,
        );
        return wide
            ? _beside(width, duration)
            : _over(context, width, duration);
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
            child: _Panel(open: open, elevated: false, child: panel),
          ),
        ),
      ),
    ],
  );

  Widget _over(BuildContext context, double width, Duration duration) => Stack(
    children: [
      Positioned.fill(child: body),
      AnimatedPositionedDirectional(
        duration: duration,
        curve: Curves.easeOutCubic,
        top: 0,
        bottom: 0,
        width: width,
        end: open ? 0 : -width,
        child: _Panel(open: open, elevated: true, child: panel),
      ),
    ],
  );
}

class _Panel extends StatelessWidget {
  const new({required this.open, required this.elevated, required this.child});

  final bool open;
  final bool elevated;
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
          elevation: elevated ? AppSizes.elevationOverlay : 0,
          child: child,
        ),
      ),
    ),
  );
}
