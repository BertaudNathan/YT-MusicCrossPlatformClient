import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/entrance.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_gradients.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/presentation/retrospective_minutes.dart';
import 'package:ytmusic_client/features/stats/presentation/retrospective_rankings.dart';
import 'package:ytmusic_client/features/stats/presentation/retrospective_summary.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Cartes de la rétrospective, dans l'ordre (stats.md), chacune avec ses
/// couleurs.
enum RetrospectiveCard {
  minutes(AppGradient.aurora),
  artists(AppGradient.ocean),
  tracks(AppGradient.sunset),
  summary(AppGradient.forest);

  new(this.colors);

  final AppGradient colors;

  /// Titre de la carte pour la rétrospective de [year].
  String titleOf(AppLocalizations l10n, int year) => switch (this) {
    minutes || summary => l10n.retrospectiveYearTitle('$year'),
    artists => l10n.statsTopArtists,
    tracks => l10n.statsTopTracks,
  };
}

/// Une carte : son titre, puis son contenu, qui défile s'il est trop grand.
class RetrospectiveCardView extends StatelessWidget {
  const new({
    required this.card,
    required this.stats,
    required this.artworks,
    required this.recording,
    required this.shown,
    super.key,
  });

  final RetrospectiveCard card;
  final YearlyStats stats;
  final StatsArtworks artworks;

  /// Les nouvelles écoutes comptent, ou l'année est terminée.
  final bool recording;

  /// Carte affichée : la seule que le clavier fait défiler.
  final bool shown;

  @override
  Widget build(BuildContext context) => Theme(
    data: _themeOn(Theme.of(context), card.colors),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: card.colors.gradient),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _Bubbles(colors: card.colors),
            Material(
              type: MaterialType.transparency,
              child: Center(
                child: SingleChildScrollView(
                  primary: shown,
                  padding: const EdgeInsetsDirectional.all(AppSizes.spaceLg),
                  child: _CardContent(this),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// Tous les textes de la carte dans la couleur prévue pour son fond.
  static ThemeData _themeOn(ThemeData theme, AppGradient colors) =>
      theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          onSurface: AppGradient.onGradient,
          onSurfaceVariant: AppGradient.onGradient,
          // Fond d'une image absente.
          surfaceContainer: colors.start,
        ),
        textTheme: theme.textTheme.apply(
          bodyColor: AppGradient.onGradient,
          displayColor: AppGradient.onGradient,
        ),
      );
}

/// Ronds décoratifs dans les deux coins. Chacun a la couleur de l'autre bout
/// du dégradé : les textes qui passent dessus restent aussi lisibles.
class _Bubbles extends StatelessWidget {
  const new({required this.colors});

  static const double _size = AppSizes.sidePanelWidth;

  final AppGradient colors;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      PositionedDirectional(
        top: -_size / 2,
        end: -_size / 3,
        child: Entrance(child: _circle(colors.end)),
      ),
      PositionedDirectional(
        bottom: -_size / 2,
        start: -_size / 3,
        child: Entrance(order: 1, child: _circle(colors.start)),
      ),
    ],
  );

  Widget _circle(Color color) => SizedBox.square(
    dimension: _size,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

class _CardContent extends StatelessWidget {
  const new(this.view);

  final RetrospectiveCardView view;

  @override
  Widget build(BuildContext context) {
    final RetrospectiveCardView(:card, :stats, :artworks, :recording) = view;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.spaceMd,
      children: [
        Entrance(
          child: AppHeading(
            child: Text(
              card.titleOf(context.l10n, stats.year),
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        switch (card) {
          RetrospectiveCard.minutes => RetrospectiveMinutes(
            stats: stats,
            artworks: artworks,
            recording: recording,
          ),
          RetrospectiveCard.artists => RetrospectiveArtists(stats, artworks),
          RetrospectiveCard.tracks => RetrospectiveTracks(stats, artworks),
          RetrospectiveCard.summary => RetrospectiveSummary(stats, artworks),
        },
      ],
    );
  }
}
