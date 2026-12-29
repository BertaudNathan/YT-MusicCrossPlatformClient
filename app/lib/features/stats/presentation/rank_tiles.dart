import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';

/// Artiste d'un classement et son temps d'écoute.
class ArtistRankTile extends StatelessWidget {
  const new({
    required this.rank,
    required this.ranked,
    this.share,
    this.onTap,
    super.key,
  });

  final int rank;
  final RankedArtist ranked;

  /// Part du premier du classement, de 0 à 1 ; sans elle, pas de barre.
  final double? share;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => _RankTile(
    rank: rank,
    title: ranked.artist.name,
    value: context.l10n.statsArtistMinutes(ranked.listened.inMinutes),
    share: share,
    onTap: onTap,
  );
}

/// Titre d'un classement et son nombre d'écoutes.
class TrackRankTile extends StatelessWidget {
  const new({required this.rank, required this.ranked, this.share, super.key});

  final int rank;
  final RankedTrack ranked;

  /// Part du premier du classement, de 0 à 1 ; sans elle, pas de barre.
  final double? share;

  @override
  Widget build(BuildContext context) => _RankTile(
    rank: rank,
    title: ranked.track.title,
    subtitle: ranked.track.artists.map((artist) => artist.name).join(', '),
    value: context.l10n.statsTrackPlays(ranked.plays),
    share: share,
  );
}

/// Ligne d'un classement, lue d'un seul tenant. La barre ne fait que répéter
/// le nombre écrit : elle est muette pour les lecteurs d'écran.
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
  final double? share;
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
          if (share case final share?)
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: share,
                // Par défaut, le thème donne la même couleur aux deux.
                backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
              ),
            ),
        ],
      ),
      onTap: onTap,
    ),
  );
}
