import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/presentation/rank_tiles.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Cartes de la rétrospective, dans l'ordre (stats.md).
enum RetrospectiveCard {
  minutes,
  artists,
  tracks,
  summary;

  /// Titre de la carte pour la rétrospective de [year].
  String titleOf(AppLocalizations l10n, int year) => switch (this) {
    minutes || summary => l10n.retrospectiveYearTitle('$year'),
    artists => l10n.statsTopArtists,
    tracks => l10n.statsTopTracks,
  };

  /// La première carte et les titres sont sur la couleur de l'app.
  bool get _vivid => this == minutes || this == tracks;
}

/// Une carte : son titre, puis son contenu, qui défile s'il est trop grand.
class RetrospectiveCardView extends StatelessWidget {
  const new({
    required this.card,
    required this.stats,
    required this.recording,
    super.key,
  });

  final RetrospectiveCard card;
  final YearlyStats stats;

  /// Les nouvelles écoutes comptent, ou l'année est terminée.
  final bool recording;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (text, background) = card._vivid
        ? (colors.onPrimary, colors.primary)
        : (colors.onSurface, colors.surfaceContainer);
    return Theme(
      data: _themeOn(Theme.of(context), text),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        clipBehavior: Clip.antiAlias,
        child: SizedBox.expand(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.all(AppSizes.spaceLg),
              child: _CardContent(this),
            ),
          ),
        ),
      ),
    );
  }

  /// Tous les textes de la carte dans la couleur prévue pour son fond.
  static ThemeData _themeOn(ThemeData theme, Color text) => theme.copyWith(
    colorScheme: theme.colorScheme.copyWith(
      onSurface: text,
      onSurfaceVariant: text,
    ),
    textTheme: theme.textTheme.apply(bodyColor: text, displayColor: text),
  );
}

class _CardContent extends StatelessWidget {
  const new(this.view);

  final RetrospectiveCardView view;

  @override
  Widget build(BuildContext context) {
    final RetrospectiveCardView(:card, :stats, :recording) = view;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.spaceMd,
      children: [
        Semantics(
          header: true,
          child: Text(
            card.titleOf(context.l10n, stats.year),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        switch (card) {
          RetrospectiveCard.minutes => _Minutes(stats, recording: recording),
          RetrospectiveCard.artists => _Artists(stats),
          RetrospectiveCard.tracks => _Tracks(stats),
          RetrospectiveCard.summary => _Summary(stats),
        },
      ],
    );
  }
}

/// Minutes de l'année ; des données incomplètes sont signalées.
class _Minutes extends StatelessWidget {
  const new(this.stats, {required this.recording});

  final YearlyStats stats;
  final bool recording;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.spaceMd,
      children: [
        Text(
          l10n.statsMinutes(stats.minutes),
          style: Theme.of(context).textTheme.displayMedium,
        ),
        if (stats.since case final since?) Text(l10n.statsSince(since)),
        if (!recording) Text(l10n.statsRecordingOff),
      ],
    );
  }
}

class _Artists extends StatelessWidget {
  const new(this.stats);

  final YearlyStats stats;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (stats.topArtists.isEmpty) Text(context.l10n.retrospectiveNoArtists),
      for (final (index, ranked) in stats.topArtists.indexed)
        ArtistRankTile(rank: index + 1, ranked: ranked),
    ],
  );
}

class _Tracks extends StatelessWidget {
  const new(this.stats);

  final YearlyStats stats;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (stats.topTracks.isEmpty) Text(context.l10n.statsNoTopTracks),
      for (final (index, ranked) in stats.topTracks.indexed)
        TrackRankTile(rank: index + 1, ranked: ranked),
    ],
  );
}

/// Toute l'année sur une carte ; un classement vide n'y figure pas.
class _Summary extends StatelessWidget {
  const new(this.stats);

  final YearlyStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.spaceSm,
      children: [
        Text(
          l10n.statsMinutes(stats.minutes),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        ..._ranking(context, l10n.statsTopArtists, [
          for (final ranked in stats.topArtists) ranked.artist.name,
        ]),
        ..._ranking(context, l10n.statsTopTracks, [
          for (final ranked in stats.topTracks) ranked.track.title,
        ]),
      ],
    );
  }

  List<Widget> _ranking(
    BuildContext context,
    String title,
    List<String> names,
  ) => [
    if (names.isNotEmpty)
      Padding(
        padding: const EdgeInsetsDirectional.only(top: AppSizes.spaceMd),
        child: Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
      ),
    for (final (index, name) in names.indexed)
      Text(context.l10n.retrospectiveRank(index + 1, name)),
  ];
}
