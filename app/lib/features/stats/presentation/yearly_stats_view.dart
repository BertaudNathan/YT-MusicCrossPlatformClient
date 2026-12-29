import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';

/// Minutes écoutées, top artistes et top titres d'une année. Les barres ne
/// font que répéter le nombre écrit à côté : elles sont muettes pour les
/// lecteurs d'écran.
class YearlyStatsView extends StatelessWidget {
  const new({
    required this.stats,
    required this.recording,
    required this.onOpenArtist,
    super.key,
  });

  final YearlyStats stats;

  /// Les nouvelles écoutes comptent, ou l'année est terminée.
  final bool recording;
  final ValueChanged<String> onOpenArtist;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
        child: ListView(
          children: [
            _Total(stats: stats, recording: recording),
            SectionHeader(l10n.statsTopArtists),
            ..._artists(context),
            SectionHeader(l10n.statsTopTracks),
            if (stats.topTracks.isEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSizes.spaceMd,
                ),
                child: Text(l10n.statsNoTopTracks),
              ),
            ..._tracks(context),
          ],
        ),
      ),
    );
  }

  Iterable<Widget> _artists(BuildContext context) sync* {
    final most = stats.topArtists.firstOrNull?.listened ?? Duration.zero;
    for (final (index, ranked) in stats.topArtists.indexed) {
      final page = ranked.artist.pageId;
      yield _RankTile(
        rank: index + 1,
        title: ranked.artist.name,
        value: context.l10n.statsArtistMinutes(ranked.listened.inMinutes),
        share: ranked.listened.inMilliseconds / most.inMilliseconds,
        onTap: page == null ? null : () => onOpenArtist(page),
      );
    }
  }

  Iterable<Widget> _tracks(BuildContext context) sync* {
    final most = stats.topTracks.firstOrNull?.plays ?? 0;
    for (final (index, ranked) in stats.topTracks.indexed) {
      yield _RankTile(
        rank: index + 1,
        title: ranked.track.title,
        subtitle: ranked.track.artists.map((a) => a.name).join(', '),
        value: context.l10n.statsTrackPlays(ranked.plays),
        share: ranked.plays / most,
      );
    }
  }
}

/// Minutes de l'année et depuis quand l'historique est connu : des données
/// incomplètes sont signalées (stats.md).
class _Total extends StatelessWidget {
  const new({required this.stats, required this.recording});

  final YearlyStats stats;
  final bool recording;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSizes.spaceSm,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.statsYearTitle('${stats.year}'),
              style: textTheme.titleMedium,
            ),
          ),
          Text(l10n.statsMinutes(stats.minutes), style: textTheme.displaySmall),
          if (stats.since case final since?) Text(l10n.statsSince(since)),
          if (!recording) Text(l10n.statsRecordingOff),
        ],
      ),
    );
  }
}

/// Ligne d'un classement, lue d'un seul tenant.
class _RankTile extends StatelessWidget {
  const new({
    required this.rank,
    required this.title,
    required this.value,
    required this.share,
    this.subtitle = '',
    this.onTap,
  });

  final int rank;
  final String title;
  final String subtitle;

  /// Nombre qui fait le classement, écrit en toutes lettres.
  final String value;

  /// Part du premier du classement, de 0 à 1.
  final double share;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: ListTile(
      leading: Text('$rank', style: Theme.of(context).textTheme.titleLarge),
      title: Text(title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSizes.spaceXs,
        children: [
          if (subtitle.isNotEmpty) Text(subtitle),
          Text(value),
          ExcludeSemantics(child: LinearProgressIndicator(value: share)),
        ],
      ),
      onTap: onTap,
    ),
  );
}
