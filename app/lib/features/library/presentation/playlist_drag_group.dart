import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Lignes glissées ensemble : celle tenue, [held], à sa place sous le doigt,
/// entre celles de la sélection qui la précèdent et la suivent. Les plus
/// proches seulement : une longue sélection couvrirait l'écran ; leur nombre
/// est toujours dit.
class PlaylistDragGroup extends StatefulWidget {
  const new({
    required this.held,
    required this.above,
    required this.below,
    required this.rowBuilder,
    required this.onRemoved,
    super.key,
  });

  final Widget held;

  /// Places des autres lignes, dans l'ordre de la playlist.
  final List<int> above;
  final List<int> below;
  final Widget Function(int index) rowBuilder;

  /// La ligne tenue a fini de rejoindre sa place.
  final VoidCallback onRemoved;

  /// Lignes montrées de chaque côté de celle tenue.
  static const _shown = 3;

  @override
  State<PlaylistDragGroup> createState() => _PlaylistDragGroupState();
}

class _PlaylistDragGroupState extends State<PlaylistDragGroup> {
  @override
  void dispose() {
    final onRemoved = widget.onRemoved;
    WidgetsBinding.instance.addPostFrameCallback((_) => onRemoved());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PlaylistDragGroup(:above, :below) = widget;
    final count = above.length + below.length + 1;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _beside(
          above.skip(max(0, above.length - PlaylistDragGroup._shown)),
          -1,
        ),
        _beside(below.take(PlaylistDragGroup._shown), 1),
        _lifted(widget.held),
        if (count > 1)
          PositionedDirectional(
            top: 0,
            start: 0,
            child: Badge(label: Text('$count')),
          ),
      ],
    );
  }

  /// Lignes [indexes] juste au-dessus ([side] = -1) ou au-dessous (1) de celle
  /// tenue.
  Widget _beside(Iterable<int> indexes, double side) => Positioned(
    top: side < 0 ? 0 : null,
    bottom: side < 0 ? null : 0,
    left: 0,
    right: 0,
    child: FractionalTranslation(
      translation: Offset(0, side),
      child: _lifted(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [for (final index in indexes) widget.rowBuilder(index)],
        ),
      ),
    ),
  );

  Widget _lifted(Widget child) => Material(
    elevation: AppSizes.elevationRaised,
    color: Theme.of(context).colorScheme.surfaceContainer,
    child: child,
  );
}
