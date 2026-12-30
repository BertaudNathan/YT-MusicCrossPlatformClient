import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/presentation/rank_tiles.dart';

/// Minutes écoutées, top artistes et top titres d'une année.
class YearlyStatsView extends StatelessWidget {
  const new({
    required this.stats,
    required this.recording,
    required this.onOpenArtist,
    required this.onOpenRetrospective,
    super.key,
  });

  final YearlyStats stats;

  /// Les nouvelles écoutes comptent, ou l'année est terminée.
  final bool recording;
  final ValueChanged<String> onOpenArtist;

  /// `null` tant que la rétrospective de l'année n'est pas disponible.
  final VoidCallback? onOpenRetrospective;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
        child: ListView(
          // Le clavier la fait défiler aussi sur ordinateur (WCAG 2.1.1).
          primary: true,
          children: [
            _Total(stats: stats, recording: recording),
            if (onOpenRetrospective case final open?)
              _RetrospectiveButton(onPressed: open),
            SectionHeader(l10n.statsTopArtists),
            ..._artists(),
            SectionHeader(l10n.statsTopTracks),
            if (stats.topTracks.isEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSizes.spaceMd,
                ),
                child: Text(l10n.statsNoTopTracks),
              ),
            ..._tracks(),
          ],
        ),
      ),
    );
  }

  Iterable<Widget> _artists() sync* {
    final most = stats.topArtists.firstOrNull?.listened ?? Duration.zero;
    for (final (index, ranked) in stats.topArtists.indexed) {
      final page = ranked.artist.pageId;
      yield ArtistRankTile(
        rank: index + 1,
        ranked: ranked,
        share: ranked.listened.inMilliseconds / most.inMilliseconds,
        onTap: page == null ? null : () => onOpenArtist(page),
      );
    }
  }

  Iterable<Widget> _tracks() sync* {
    final most = stats.topTracks.firstOrNull?.plays ?? 0;
    for (final (index, ranked) in stats.topTracks.indexed) {
      yield TrackRankTile(
        rank: index + 1,
        ranked: ranked,
        share: ranked.plays / most,
      );
    }
  }
}

class _RetrospectiveButton extends StatelessWidget {
  const new({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: AppSizes.spaceMd,
    ),
    child: AppButton(
      icon: Icons.auto_awesome,
      label: context.l10n.retrospectiveTitle,
      onPressed: onPressed,
    ),
  );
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
          AppHeading(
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
