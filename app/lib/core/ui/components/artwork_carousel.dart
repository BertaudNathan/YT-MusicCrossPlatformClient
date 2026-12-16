import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/tokens/app_durations.dart';

/// Pochettes de la file côte à côte (US-PLAYER-09) : balayée, la pochette
/// voisine glisse à l'écran pendant le geste, et le titre où elle s'arrête
/// est passé à [onSettled]. Un titre changé ailleurs (bouton, fin du titre)
/// fait glisser le carrousel jusqu'à lui, sans rappel.
///
/// Au doigt ou au stylet seulement ; jamais seule façon d'agir (WCAG
/// 2.5.1), donc ignoré des lecteurs d'écran.
class ArtworkCarousel extends StatefulWidget {
  const new({
    required this.artworks,
    required this.current,
    required this.side,
    required this.placeholder,
    required this.onSettled,
    super.key,
  });

  /// Pochettes des titres, dans l'ordre de lecture.
  final List<Uri?> artworks;

  /// Position du titre en cours dans [artworks].
  final int current;

  /// Côté de chaque pochette.
  final double side;
  final IconData placeholder;
  final ValueChanged<int> onSettled;

  @override
  State<ArtworkCarousel> createState() => _ArtworkCarouselState();
}

class _ArtworkCarouselState extends State<ArtworkCarousel> {
  late final PageController _controller = PageController(
    initialPage: widget.current,
  );

  @override
  void didUpdateWidget(ArtworkCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Seul un vrai changement de titre déplace le carrousel : une
    // reconstruction avant que le lecteur ait suivi le geste ne le ramène
    // pas en arrière.
    if (widget.current != oldWidget.current) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _follow() {
    if (!mounted || !_controller.hasClients) return;
    final shown = _controller.page?.round();
    if (shown == widget.current) return;
    final duration = AppDurations.of(context, AppDurations.panel);
    final near = shown != null && (shown - widget.current).abs() == 1;
    if (near && duration > Duration.zero) {
      _controller.animateToPage(
        widget.current,
        duration: duration,
        curve: Curves.easeOutCubic,
      );
    } else {
      _controller.jumpToPage(widget.current);
    }
  }

  bool _onEnd(ScrollEndNotification notification) {
    final page = _controller.page?.round();
    if (page != null && page != widget.current) widget.onSettled(page);
    return false;
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ScrollConfiguration(
      // Ni souris ni pavé tactile : sur desktop, les boutons suffisent.
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: const {
          PointerDeviceKind.touch,
          PointerDeviceKind.stylus,
          PointerDeviceKind.invertedStylus,
        },
      ),
      child: NotificationListener<ScrollEndNotification>(
        onNotification: _onEnd,
        child: SizedBox(height: widget.side, child: _pages()),
      ),
    ),
  );

  Widget _pages() => PageView.builder(
    controller: _controller,
    itemCount: widget.artworks.length,
    itemBuilder: (context, index) => Center(
      child: ArtworkImage(
        uri: widget.artworks[index],
        placeholder: widget.placeholder,
        size: widget.side,
      ),
    ),
  );
}
