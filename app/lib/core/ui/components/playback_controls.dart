import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Précédent, lecture/pause, suivant. Pendant le chargement, un indicateur
/// remplace lecture/pause.
class PlaybackControls extends StatelessWidget {
  const new({
    required this.playing,
    required this.loading,
    required this.onPrevious,
    required this.onToggle,
    required this.onNext,
    super.key,
  });

  final bool playing;
  final bool loading;
  final VoidCallback onPrevious;
  final VoidCallback onToggle;

  /// `null` au dernier titre.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIconButton(
          icon: Icons.skip_previous,
          label: l10n.playerPreviousButton,
          onPressed: onPrevious,
        ),
        if (loading)
          const _Loading()
        else
          AppIconButton(
            icon: playing ? Icons.pause : Icons.play_arrow,
            label: playing ? l10n.playerPauseButton : l10n.playerPlayButton,
            onPressed: onToggle,
          ),
        AppIconButton(
          icon: Icons.skip_next,
          label: l10n.playerNextButton,
          onPressed: onNext,
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppSizes.minTapTarget,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
        child: CircularProgressIndicator(
          semanticsLabel: context.l10n.playerLoadingLabel,
        ),
      ),
    );
  }
}
