import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/entrance.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/presentation/rank_tiles.dart';

/// Top artistes : le premier en grand, les autres dessous.
class RetrospectiveArtists extends StatelessWidget {
  const new(this.stats, this.artworks, {super.key});

  final YearlyStats stats;
  final StatsArtworks artworks;

  @override
  Widget build(BuildContext context) => _Ranking(
    empty: context.l10n.retrospectiveNoArtists,
    children: [
      for (final (index, ranked) in stats.topArtists.indexed)
        if (index == 0)
          _First(
            image: RankImage(artworks.ofArtist(ranked), round: true, big: true),
            title: ranked.artist.name,
            value: context.l10n.statsArtistMinutes(ranked.listened.inMinutes),
          )
        else
          ArtistRankTile(
            rank: index + 1,
            ranked: ranked,
            image: RankImage(artworks.ofArtist(ranked), round: true),
          ),
    ],
  );
}

/// Top titres : le premier en grand, les autres dessous.
class RetrospectiveTracks extends StatelessWidget {
  const new(this.stats, this.artworks, {super.key});

  final YearlyStats stats;
  final StatsArtworks artworks;

  @override
  Widget build(BuildContext context) => _Ranking(
    empty: context.l10n.statsNoTopTracks,
    children: [
      for (final (index, ranked) in stats.topTracks.indexed)
        if (index == 0)
          _First(
            image: RankImage(artworks.ofTrack(ranked.track), big: true),
            title: ranked.track.title,
            subtitle: ranked.track.artists.map((a) => a.name).join(', '),
            value: context.l10n.statsTrackPlays(ranked.plays),
          )
        else
          TrackRankTile(
            rank: index + 1,
            ranked: ranked,
            image: RankImage(artworks.ofTrack(ranked.track)),
          ),
    ],
  );
}

/// Photo ronde d'un artiste ou pochette d'un titre.
class RankImage extends StatelessWidget {
  const new(this.artwork, {this.round = false, this.big = false, super.key});

  final ArtworkUrl? artwork;
  final bool round;

  /// Celle du premier du classement.
  final bool big;

  @override
  Widget build(BuildContext context) => ArtworkImage(
    uri: artwork?.uri,
    placeholder: round ? Icons.person : Icons.music_note,
    round: round,
    size: big ? AppSizes.artworkMd : AppSizes.artworkSm,
  );
}

/// Lignes d'un classement, qui entrent l'une après l'autre.
class _Ranking extends StatelessWidget {
  const new({required this.empty, required this.children});

  /// Ce qui explique un classement vide.
  final String empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (children.isEmpty) Text(empty, textAlign: TextAlign.center),
      for (final (index, child) in children.indexed)
        Entrance(order: index + 1, child: child),
    ],
  );
}

/// Premier du classement, lu d'un seul tenant avec son rang.
class _First extends StatelessWidget {
  const new({
    required this.image,
    required this.title,
    required this.value,
    this.subtitle = '',
  });

  final Widget image;
  final String title;
  final String subtitle;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(bottom: AppSizes.spaceSm),
        child: Column(
          spacing: AppSizes.spaceXs,
          children: [
            image,
            Text('1', style: textTheme.titleLarge),
            Text(
              title,
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (subtitle.isNotEmpty)
              Text(subtitle, textAlign: TextAlign.center),
            Text(value, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
