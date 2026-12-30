import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Entoure l'élément qui a le focus, quel qu'il soit, dès que le clavier sert
/// (WCAG 2.4.7) : la teinte de Material se distingue trop peu du fond. Le
/// contour a deux tons, pour trancher sur toute couleur.
///
/// Un champ de texte garde sa propre marque (bordure et curseur). Le contour
/// disparaît dès qu'on revient à la souris ou au doigt.
class FocusRing extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing> {
  bool _byKeyboard = false;
  Rect? _target;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    FocusManager.instance.addListener(_askFrame);
    _followNextFrame();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    FocusManager.instance.removeListener(_askFrame);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setKeyboard(used: false),
      child: CustomPaint(
        foregroundPainter: FocusRingPainter(
          target: _target,
          outer: colors.onSurface,
          inner: colors.surface,
        ),
        child: widget.child,
      ),
    );
  }

  /// La touche poursuit sa route.
  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent) _setKeyboard(used: true);
    return false;
  }

  void _setKeyboard({required bool used}) {
    if (used == _byKeyboard) return;
    _byKeyboard = used;
    _askFrame();
  }

  void _askFrame() => WidgetsBinding.instance.ensureVisualUpdate();

  /// Suit l'élément après chaque image dessinée (défilement, animation) ;
  /// n'en demande une de plus que s'il a bougé.
  void _followNextFrame() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final target = _byKeyboard ? _focused() : null;
    if (target != _target) setState(() => _target = target);
    _followNextFrame();
  });

  Rect? _focused() {
    final node = FocusManager.instance.primaryFocus;
    final at = node?.context;
    if (node == null || at == null || !at.mounted) return null;
    if (node is FocusScopeNode || node.skipTraversal) return null;
    if (at.findAncestorStateOfType<EditableTextState>() != null) return null;
    var rect = _rectOf(at);
    var list = at.findAncestorStateOfType<ScrollableState>();
    // Jamais au-delà de la zone qui défile : l'élément peut en dépasser.
    while (rect != null && list != null) {
      final visible = _rectOf(list.context);
      if (visible != null) rect = rect.intersect(visible);
      list = list.context.findAncestorStateOfType<ScrollableState>();
    }
    return rect == null || rect.isEmpty ? null : rect;
  }

  Rect? _rectOf(BuildContext of) {
    final box = of.findRenderObject();
    final here = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(here),
      Offset.zero & box.size,
    );
  }
}

/// Dessine le contour autour de [target], sans sortir de l'écran.
class FocusRingPainter extends CustomPainter {
  const new({required this.target, required this.outer, required this.inner});

  /// `null` : rien à entourer.
  final Rect? target;
  final Color outer;
  final Color inner;

  @override
  void paint(Canvas canvas, Size size) {
    final target = this.target;
    if (target == null) return;
    const width = AppSizes.focusRingWidth;
    final edge = target
        .inflate(width * 2)
        .intersect(Offset.zero & size)
        .deflate(width / 2);
    _stroke(canvas, edge, outer);
    _stroke(canvas, edge.deflate(width), inner);
  }

  void _stroke(Canvas canvas, Rect rect, Color color) => canvas.drawRRect(
    RRect.fromRectAndRadius(rect, const Radius.circular(AppSizes.radiusSm)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.focusRingWidth
      ..color = color,
  );

  @override
  bool shouldRepaint(FocusRingPainter oldDelegate) =>
      target != oldDelegate.target ||
      outer != oldDelegate.outer ||
      inner != oldDelegate.inner;
}
