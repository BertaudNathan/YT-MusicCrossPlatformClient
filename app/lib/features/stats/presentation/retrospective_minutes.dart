import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/entrance.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_durations.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';

/// Minutes de l'année sous un éventail de pochettes ; des données incomplètes
/// sont signalées.
class RetrospectiveMinutes extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final covers = {
      for (final ranked in stats.topTracks) ?artworks.ofTrack(ranked.track),
    };
    return Column(
      spacing: AppSizes.spaceMd,
      children: [
        if (covers.isNotEmpty) _CoverFan([...covers.take(_CoverFan.most)]),
        _CountedMinutes(stats.minutes),
        if (stats.since case final since?)
          _Note(l10n.statsSince(since), order: 4),
        if (!recording) _Note(l10n.statsRecordingOff, order: 5),
      ],
    );
  }
}

/// Le nombre monte jusqu'aux minutes de l'année ; le lecteur d'écran lit tout
/// de suite le bon.
class _CountedMinutes extends StatelessWidget {
  const new(this.minutes);

  final int minutes;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<int>(
    tween: IntTween(begin: 0, end: minutes),
    duration: AppDurations.of(context, AppDurations.countUp),
    curve: Curves.easeOutCubic,
    builder: (context, shown, _) => Text(
      context.l10n.statsMinutes(shown),
      semanticsLabel: context.l10n.statsMinutes(minutes),
      style: Theme.of(context).textTheme.displayMedium,
      textAlign: TextAlign.center,
    ),
  );
}

class _Note extends StatelessWidget {
  const new(this.text, {required this.order});

  final String text;
  final int order;

  @override
  Widget build(BuildContext context) => Entrance(
    order: order,
    child: Text(text, textAlign: TextAlign.center),
  );
}

/// Pochettes en éventail, la première devant.
class _CoverFan extends StatelessWidget {
  const new(this.covers);

  /// Nombre de pochettes, au plus.
  static const most = 3;

  static const double _size = AppSizes.artworkProfile;
  static const double _spread = AppSizes.iconLg * 1.5;

  /// Inclinaison des pochettes de côté, en radians.
  static const _tilt = 0.2;

  /// Côté de chaque pochette : devant, à gauche, à droite.
  static const List<int> _sides = [0, -1, 1];

  final List<ArtworkUrl> covers;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSizes.spaceMd),
    child: Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        for (final (index, cover) in covers.indexed.toList().reversed)
          Transform.translate(
            offset: Offset(_sides[index] * _spread, 0),
            child: Transform.rotate(
              angle: _sides[index] * _tilt,
              child: Entrance(
                order: index + 1,
                child: ArtworkImage(
                  uri: cover.uri,
                  placeholder: Icons.music_note,
                  size: _size,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
