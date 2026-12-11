import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';

/// Lecture aléatoire (US-QUEUE-04). L'état se lit dans l'icône (version
/// « activée ») et est annoncé « sélectionné », pas dans la couleur seule.
class ShuffleButton extends StatelessWidget {
  const new({required this.shuffled, required this.onPressed, super.key});

  final bool shuffled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      isSelected: shuffled,
      icon: const Icon(Icons.shuffle),
      selectedIcon: const Icon(Icons.shuffle_on),
      tooltip: context.l10n.queueShuffleLabel,
      onPressed: onPressed,
    );
  }
}

/// Répétition : aucune, file, titre (US-QUEUE-04). Le libellé dit le mode
/// en cours.
class RepeatButton extends StatelessWidget {
  const new({required this.repeat, required this.onPressed, super.key});

  final PlaybackRepeat repeat;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IconButton(
      isSelected: repeat != PlaybackRepeat.off,
      icon: const Icon(Icons.repeat),
      selectedIcon: Icon(
        repeat == PlaybackRepeat.one ? Icons.repeat_one_on : Icons.repeat_on,
      ),
      tooltip: switch (repeat) {
        PlaybackRepeat.off => l10n.queueRepeatOff,
        PlaybackRepeat.all => l10n.queueRepeatAll,
        PlaybackRepeat.one => l10n.queueRepeatOne,
      },
      onPressed: onPressed,
    );
  }
}

/// Bouton « aléatoire » de [queue] (mini-lecteur, plein écran).
Widget shuffleControlOf(PlaybackQueue? queue, PlayerController player) =>
    ShuffleButton(
      shuffled: queue?.shuffled ?? false,
      onPressed: player.toggleShuffle,
    );

/// Bouton « répétition » de [queue] (mini-lecteur, plein écran).
Widget repeatControlOf(PlaybackQueue? queue, PlayerController player) =>
    RepeatButton(
      repeat: queue?.repeat ?? PlaybackRepeat.off,
      onPressed: player.cycleRepeat,
    );
