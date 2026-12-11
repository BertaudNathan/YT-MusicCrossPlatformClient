import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/playback_controls.dart';
import 'package:ytmusic_client/core/ui/components/seek_bar.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Lecteur réduit, sous les pages : pochette, titre, contrôles et position.
class MiniPlayer extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    required this.artwork,
    required this.playing,
    required this.loading,
    required this.position,
    required this.duration,
    required this.onPrevious,
    required this.onToggle,
    required this.onNext,
    required this.onSeek,
    this.onOpenQueue,
    super.key,
  });

  final String title;
  final String subtitle;
  final Uri? artwork;
  final bool playing;
  final bool loading;
  final Duration position;
  final Duration? duration;
  final VoidCallback onPrevious;
  final VoidCallback onToggle;
  final VoidCallback? onNext;
  final ValueChanged<Duration> onSeek;

  /// `null` : pas de bouton « File d'attente » (déjà sur la file).
  final VoidCallback? onOpenQueue;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            spacing: AppSizes.spaceMd,
            children: [
              ArtworkImage(uri: artwork, placeholder: Icons.music_note),
              Expanded(
                child: _TrackText(title: title, subtitle: subtitle),
              ),
              PlaybackControls(
                playing: playing,
                loading: loading,
                onPrevious: onPrevious,
                onToggle: onToggle,
                onNext: onNext,
              ),
              if (onOpenQueue case final open?)
                AppIconButton(
                  icon: Icons.queue_music,
                  label: context.l10n.playerQueueButtonLabel,
                  onPressed: open,
                ),
            ],
          ),
          SeekBar(position: position, duration: duration, onSeek: onSeek),
        ],
      ),
    );
  }
}

/// Fond et marges du mini-lecteur.
class _Panel extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainer,
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSizes.spaceMd,
        vertical: AppSizes.spaceSm,
      ),
      child: child,
    ),
  );
}

class _TrackText extends StatelessWidget {
  const new({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.titleSmall,
        ),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.bodySmall,
        ),
      ],
    );
  }
}
