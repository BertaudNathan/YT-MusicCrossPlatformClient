import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_durations.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Contenu et panneau dépliable : à droite du contenu (fin de ligne) sur un
/// écran large, en dessous sur un téléphone, où la largeur manque pour les
/// deux côte à côte. Fermé, le panneau est hors d'atteinte du toucher, du
/// clavier et des lecteurs d'écran.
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
        return wide
            ? _beside(AppSizes.sidePanelWidth, duration)
            // La moitié basse : le lecteur garde la moitié haute.
            : _below(constraints.maxHeight / 2, duration);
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

  Widget _below(double height, Duration duration) => Column(
    children: [
      Expanded(child: body),
      AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        height: open ? height : 0,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: height,
            maxHeight: height,
            child: _Panel(open: open, child: panel),
          ),
        ),
      ),
    ],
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
