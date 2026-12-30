import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/swipe_area.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_durations.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/presentation/retrospective_cards.dart';

/// Les cartes de la rétrospective, une à la fois. Rien n'avance tout seul
/// (WCAG 2.2.2) : on passe d'une carte à l'autre par les boutons, ou en
/// balayant.
class RetrospectiveStory extends StatefulWidget {
  const new({
    required this.stats,
    required this.artworks,
    required this.recording,
    super.key,
  });

  final YearlyStats stats;
  final StatsArtworks artworks;

  /// Les nouvelles écoutes comptent, ou l'année est terminée.
  final bool recording;

  @override
  State<RetrospectiveStory> createState() => _RetrospectiveStoryState();
}

class _RetrospectiveStoryState extends State<RetrospectiveStory> {
  static const List<RetrospectiveCard> _cards = RetrospectiveCard.values;

  final PageController _pages = PageController();

  /// Carte affichée, ou vers laquelle un bouton fait glisser.
  int _index = 0;

  /// Carte vers laquelle un bouton fait glisser, le temps du trajet.
  int? _heading;

  VoidCallback? get _next => _to(_index + 1);

  VoidCallback? get _previous => _to(_index - 1);

  VoidCallback? _to(int index) =>
      index < 0 || index >= _cards.length ? null : () => _slideTo(index);

  void _slideTo(int index) {
    setState(() => _index = index);
    final duration = AppDurations.of(context, AppDurations.page);
    if (duration == Duration.zero) return _pages.jumpToPage(index);
    _heading = index;
    unawaited(
      _pages
          .animateToPage(index, duration: duration, curve: Curves.easeInOut)
          .whenComplete(() {
            if (_heading == index) _heading = null;
          }),
    );
  }

  /// La carte que le doigt amène compte dès la moitié du chemin. Celles que
  /// traverse un bouton ne comptent pas.
  void _onReached(int index) {
    if (_heading == null) setState(() => _index = index);
  }

  /// Après un balayage, la carte où il s'est arrêté. Le défilement propre à
  /// une carte trop haute (`depth` 1) ne compte pas.
  bool _onEnd(ScrollEndNotification notification) {
    final shown = _pages.page?.round();
    if (notification.depth == 0 && shown != null && shown != _index) {
      setState(() => _index = shown);
    }
    return false;
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
        child: Column(
          spacing: AppSizes.spaceSm,
          children: [
            Expanded(child: _carousel(context)),
            _navigation(context),
          ],
        ),
      ),
    ),
  );

  /// Cartes côte à côte : la voisine suit le doigt pendant le geste.
  Widget _carousel(BuildContext context) => ScrollConfiguration(
    // Ni souris ni pavé tactile : sur desktop, les boutons suffisent.
    behavior: ScrollConfiguration.of(context)
        .copyWith(dragDevices: SwipeArea.devices),
    child: NotificationListener<ScrollEndNotification>(
      onNotification: _onEnd,
      child: PageView.builder(
        controller: _pages,
        onPageChanged: _onReached,
        itemCount: _cards.length,
        itemBuilder: (context, index) => RetrospectiveCardView(
          card: _cards[index],
          stats: widget.stats,
          artworks: widget.artworks,
          recording: widget.recording,
          shown: index == _index,
        ),
      ),
    ),
  );

  Widget _navigation(BuildContext context) {
    final l10n = context.l10n;
    final title = _cards[_index].titleOf(l10n, widget.stats.year);
    return Row(
      children: [
        AppIconButton(
          icon: Icons.arrow_back,
          label: l10n.retrospectivePrevious,
          onPressed: _previous,
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              l10n.retrospectivePosition(_index + 1, _cards.length),
              semanticsLabel: l10n.retrospectivePositionLabel(
                _index + 1,
                _cards.length,
                title,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        AppIconButton(
          icon: Icons.arrow_forward,
          label: l10n.retrospectiveNext,
          onPressed: _next,
        ),
      ],
    );
  }
}
