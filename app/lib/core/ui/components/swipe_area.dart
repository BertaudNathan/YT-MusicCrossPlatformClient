import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Zone qui reconnaît les balayages au doigt ou au stylet (US-PLAYER-09 et
/// 10). Un balayage compte au-delà de [AppSizes.swipeDistance] ou s'il est
/// rapide ([AppSizes.swipeVelocity]). Vers le début de la ligne (la gauche,
/// ou la droite dans une langue écrite de droite à gauche) = suivant.
///
/// Jamais seule façon d'agir : chaque geste double un bouton (WCAG 2.5.1),
/// et n'est donc pas proposé au lecteur d'écran. Un axe sans callback laisse
/// ses gestes au parent (défilement, autre zone).
class SwipeArea extends StatefulWidget {
  const new({
    required this.child,
    this.onSwipeNext,
    this.onSwipePrevious,
    this.onSwipeUp,
    this.onSwipeDown,
    super.key,
  });

  final Widget child;
  final VoidCallback? onSwipeNext;
  final VoidCallback? onSwipePrevious;
  final VoidCallback? onSwipeUp;
  final VoidCallback? onSwipeDown;

  /// Ni souris ni pavé tactile : sur desktop, glisser sélectionne ou défile.
  static const Set<PointerDeviceKind> devices = {
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
  };

  @override
  State<SwipeArea> createState() => _SwipeAreaState();
}

class _SwipeAreaState extends State<SwipeArea> {
  /// Déplacement latéral en cours : le contenu suit le doigt.
  double _dx = 0;
  double _dy = 0;

  bool get _sideways =>
      widget.onSwipeNext != null || widget.onSwipePrevious != null;

  bool get _vertical => widget.onSwipeUp != null || widget.onSwipeDown != null;

  @override
  Widget build(BuildContext context) => GestureDetector(
    supportedDevices: SwipeArea.devices,
    // Toute la zone, vides compris (entre la pochette et le titre).
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    // Compte aussi la distance parcourue avant que le geste soit reconnu.
    dragStartBehavior: DragStartBehavior.down,
    onHorizontalDragUpdate: _sideways
        ? (details) => setState(() => _dx += details.delta.dx)
        : null,
    onHorizontalDragEnd: _sideways ? _endSideways : null,
    onHorizontalDragCancel: _sideways ? () => setState(() => _dx = 0) : null,
    onVerticalDragUpdate: _vertical
        ? (details) => _dy += details.delta.dy
        : null,
    onVerticalDragEnd: _vertical ? _endVertical : null,
    onVerticalDragCancel: _vertical ? () => _dy = 0 : null,
    child: Transform.translate(offset: Offset(_dx, 0), child: widget.child),
  );

  void _endSideways(DragEndDetails details) {
    final way = _way(_dx, details.primaryVelocity ?? 0);
    setState(() => _dx = 0);
    if (way == 0) return;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final next = (way < 0) == ltr;
    (next ? widget.onSwipeNext : widget.onSwipePrevious)?.call();
  }

  void _endVertical(DragEndDetails details) {
    final way = _way(_dy, details.primaryVelocity ?? 0);
    _dy = 0;
    if (way != 0) (way < 0 ? widget.onSwipeUp : widget.onSwipeDown)?.call();
  }

  /// -1 vers le haut ou la gauche, 1 vers le bas ou la droite, 0 : pas assez.
  static int _way(double distance, double velocity) {
    if (velocity.abs() >= AppSizes.swipeVelocity) return velocity.sign.toInt();
    if (distance.abs() >= AppSizes.swipeDistance) return distance.sign.toInt();
    return 0;
  }
}
