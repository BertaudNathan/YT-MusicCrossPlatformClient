import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';

/// Aléatoire et répétition de la file (US-QUEUE-04). L'état se lit dans
/// l'icône (version « activée ») et dans le libellé, pas dans la couleur
/// seule.
class QueueModeButtons extends StatelessWidget {
  const new({
    required this.shuffled,
    required this.repeat,
    required this.onShuffle,
    required this.onRepeat,
    super.key,
  });

  final bool shuffled;
  final PlaybackRepeat repeat;
  final VoidCallback onShuffle;
  final VoidCallback onRepeat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // État annoncé « sélectionné » par les lecteurs d'écran.
        IconButton(
          isSelected: shuffled,
          icon: const Icon(Icons.shuffle),
          selectedIcon: const Icon(Icons.shuffle_on),
          tooltip: l10n.queueShuffleLabel,
          onPressed: onShuffle,
        ),
        IconButton(
          isSelected: repeat != PlaybackRepeat.off,
          icon: const Icon(Icons.repeat),
          selectedIcon: Icon(
            repeat == PlaybackRepeat.one
                ? Icons.repeat_one_on
                : Icons.repeat_on,
          ),
          tooltip: switch (repeat) {
            PlaybackRepeat.off => l10n.queueRepeatOff,
            PlaybackRepeat.all => l10n.queueRepeatAll,
            PlaybackRepeat.one => l10n.queueRepeatOne,
          },
          onPressed: onRepeat,
        ),
      ],
    );
  }
}
