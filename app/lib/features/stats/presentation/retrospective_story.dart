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

  int _index = 0;

  /// Sens du dernier changement : 1 vers la suite, -1 vers le début.
  int _way = 1;

  VoidCallback? get _next => _to(_index + 1);

  VoidCallback? get _previous => _to(_index - 1);

  VoidCallback? _to(int index) => index < 0 || index >= _cards.length
      ? null
      : () => setState(() {
          _way = index > _index ? 1 : -1;
          _index = index;
        });

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
        child: Column(
          spacing: AppSizes.spaceSm,
          children: [
            Expanded(child: _card(context)),
            _navigation(context),
          ],
        ),
      ),
    ),
  );

  Widget _card(BuildContext context) => SwipeArea(
    // Aux deux bouts, la carte revient en place.
    onSwipeNext: () => _next?.call(),
    onSwipePrevious: () => _previous?.call(),
    child: ClipRect(child: _switcher(context)),
  );

  Widget _switcher(BuildContext context) => AnimatedSwitcher(
    duration: AppDurations.of(context, AppDurations.page),
    transitionBuilder: _slide,
    child: RetrospectiveCardView(
      key: ValueKey(_index),
      card: _cards[_index],
      stats: widget.stats,
      artworks: widget.artworks,
      recording: widget.recording,
    ),
  );

  /// La nouvelle carte pousse l'ancienne : l'une arrive du côté où l'on va,
  /// l'autre part à l'opposé. Le côté se lit à chaque image, car l'ancienne
  /// carte garde la transition de son arrivée.
  Widget _slide(Widget child, Animation<double> animation) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final side = child?.key == ValueKey(_index) ? _way : -_way;
      // Courbe symétrique : les deux cartes restent bord à bord.
      final away = 1 - Curves.easeInOut.transform(animation.value);
      final ltr = Directionality.of(context) == TextDirection.ltr;
      return FractionalTranslation(
        translation: Offset((ltr ? side : -side) * away, 0),
        child: child,
      );
    },
    child: child,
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
