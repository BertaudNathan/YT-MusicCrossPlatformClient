import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/swipe_area.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_durations.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/presentation/retrospective_cards.dart';

/// Les cartes de la rétrospective, une à la fois. Rien n'avance tout seul
/// (WCAG 2.2.2) : on passe d'une carte à l'autre par les boutons, ou en
/// balayant.
class RetrospectiveStory extends StatefulWidget {
  const new({required this.stats, required this.recording, super.key});

  final YearlyStats stats;

  /// Les nouvelles écoutes comptent, ou l'année est terminée.
  final bool recording;

  @override
  State<RetrospectiveStory> createState() => _RetrospectiveStoryState();
}

class _RetrospectiveStoryState extends State<RetrospectiveStory> {
  static const List<RetrospectiveCard> _cards = RetrospectiveCard.values;

  int _index = 0;

  VoidCallback? get _next => _to(_index + 1);

  VoidCallback? get _previous => _to(_index - 1);

  VoidCallback? _to(int index) => index < 0 || index >= _cards.length
      ? null
      : () => setState(() => _index = index);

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
    child: AnimatedSwitcher(
      duration: AppDurations.of(context, AppDurations.panel),
      child: RetrospectiveCardView(
        key: ValueKey(_index),
        card: _cards[_index],
        stats: widget.stats,
        recording: widget.recording,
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
