import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/settings/presentation/audio_quality_controller.dart';

/// Qualité audio en Wi-Fi et en données mobiles (US-PLAYER-05) : chaque
/// choix vaut pour l'appareil, à partir du titre suivant.
class AudioQualitySection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final choices = ref.watch(audioQualityChoicesProvider);
    final controller = ref.read(audioQualityChoicesProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.settingsAudioQualityTitle),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSizes.spaceMd,
          ),
          child: Text(l10n.settingsAudioQualityDetail),
        ),
        QualityChoices(
          title: l10n.settingsAudioQualityUnmetered,
          chosen: choices.unmetered,
          onChosen: controller.chooseUnmetered,
        ),
        QualityChoices(
          title: l10n.settingsAudioQualityMobile,
          chosen: choices.mobile,
          onChosen: controller.chooseMobile,
        ),
      ],
    );
  }
}

/// Les trois qualités, sous leur titre : pour un réseau, ou pour les
/// téléchargements.
class QualityChoices extends StatelessWidget {
  const new({
    required this.title,
    required this.chosen,
    required this.onChosen,
    super.key,
  });

  final String title;
  final AudioQuality chosen;
  final Future<void> Function(AudioQuality quality) onChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KeyedSubtree(
      key: ValueKey('audio-quality-$title'),
      child: RadioGroup<AudioQuality>(
        groupValue: chosen,
        onChanged: (quality) {
          if (quality != null) unawaited(onChosen(quality));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title),
            for (final (quality, label) in [
              (AudioQuality.low, l10n.settingsAudioQualityLow),
              (AudioQuality.normal, l10n.settingsAudioQualityNormal),
              (AudioQuality.high, l10n.settingsAudioQualityHigh),
            ])
              RadioListTile<AudioQuality>(value: quality, title: Text(label)),
          ],
        ),
      ),
    );
  }
}
