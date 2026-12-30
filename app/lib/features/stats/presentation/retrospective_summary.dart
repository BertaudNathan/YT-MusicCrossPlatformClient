import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/entrance.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';

typedef _Line = ({String name, ArtworkUrl? artwork});

/// Toute l'année sur une carte ; un classement vide n'y figure pas.
class RetrospectiveSummary extends StatelessWidget {
  const new(this.stats, this.artworks, {super.key});

  final YearlyStats stats;
  final StatsArtworks artworks;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final artists = [
      for (final ranked in stats.topArtists)
        (name: ranked.artist.name, artwork: artworks.ofArtist(ranked)),
    ];
    final tracks = [
      for (final ranked in stats.topTracks)
        (name: ranked.track.title, artwork: artworks.ofTrack(ranked.track)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.spaceMd,
      children: [
        Entrance(
          order: 1,
          child: Text(
            l10n.statsMinutes(stats.minutes),
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        if (artists.isNotEmpty)
          Entrance(
            order: 2,
            child: _Ranking(l10n.statsTopArtists, artists, round: true),
          ),
        if (tracks.isNotEmpty)
          Entrance(order: 3, child: _Ranking(l10n.statsTopTracks, tracks)),
      ],
    );
  }
}

class _Ranking extends StatelessWidget {
  const new(this.title, this.lines, {this.round = false});

  final String title;
  final List<_Line> lines;

  /// Photos rondes, pour des artistes.
  final bool round;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSizes.spaceSm,
    children: [
      AppHeading(
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      for (final (index, line) in lines.indexed)
        Row(
          spacing: AppSizes.spaceSm,
          children: [
            ArtworkImage(
              uri: line.artwork?.uri,
              placeholder: round ? Icons.person : Icons.music_note,
              size: AppSizes.artworkXs,
              round: round,
            ),
            Expanded(
              child: Text(context.l10n.retrospectiveRank(index + 1, line.name)),
            ),
          ],
        ),
    ],
  );
}
