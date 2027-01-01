import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/swipe_area.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Zone qu'on replie en la tirant vers le bas au doigt (US-QUEUE-06) : depuis
/// son en-tête, ou depuis sa liste quand elle est déjà en haut ; sinon, le
/// geste fait défiler la liste. Double un bouton (WCAG 2.5.1).
class PullDownArea extends StatefulWidget {
  const new({required this.onPullDown, required this.child, super.key});

  final VoidCallback? onPullDown;
  final Widget child;

  @override
  State<PullDownArea> createState() => _PullDownAreaState();
}

class _PullDownAreaState extends State<PullDownArea> {
  /// Distance tirée au-delà du haut de la liste pendant le geste.
  double _pulled = 0;

  @override
  Widget build(BuildContext context) => SwipeArea(
    onSwipeDown: widget.onPullDown,
    child: NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: widget.child,
    ),
  );

  bool _onScroll(ScrollNotification notification) {
    switch (notification) {
      case ScrollStartNotification():
        _pulled = 0;
      // Android : la liste s'arrête en haut et signale le reste du geste.
      case OverscrollNotification(:final overscroll, dragDetails: _?)
          when overscroll < 0:
        _pull(_pulled - overscroll);
      // iOS, macOS : la liste dépasse son début.
      case ScrollUpdateNotification(:final metrics, dragDetails: _?)
          when metrics.pixels < metrics.minScrollExtent:
        _pull(metrics.minScrollExtent - metrics.pixels);
      default:
    }
    return false;
  }

  // Une fois par geste : au moment où la distance est franchie.
  void _pull(double distance) {
    final before = _pulled;
    _pulled = distance;
    if (before < AppSizes.swipeDistance && distance >= AppSizes.swipeDistance) {
      widget.onPullDown?.call();
    }
  }
}
