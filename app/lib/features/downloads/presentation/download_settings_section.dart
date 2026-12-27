import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/settings/presentation/audio_quality_section.dart';
import 'package:ytmusic_client/features/settings/presentation/download_settings_controller.dart';

/// Réseau et qualité des téléchargements (US-OFFLINE-03). Absente là où rien
/// ne se télécharge (web) ; « Wi-Fi uniquement » seulement là où le système
/// sait faire attendre les transferts (Android, iOS).
class DownloadSettingsSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final platform = ref.watch(downloadPlatformProvider);
    if (!platform.supported) return const SizedBox.shrink();
    final l10n = context.l10n;
    final settings = ref.watch(downloadSettingsProvider);
    final controller = ref.read(downloadSettingsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.settingsDownloadsTitle),
        if (platform.waitsForWifi)
          SwitchListTile(
            value: settings.wifiOnly,
            onChanged: (only) =>
                unawaited(controller.chooseWifiOnly(only: only)),
            title: Text(l10n.settingsDownloadWifiOnly),
            subtitle: Text(l10n.settingsDownloadWifiOnlyDetail),
          ),
        QualityChoices(
          title: l10n.settingsDownloadQuality,
          chosen: settings.quality,
          onChosen: controller.chooseQuality,
        ),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSizes.spaceMd,
          ),
          child: Text(l10n.settingsDownloadQualityDetail),
        ),
      ],
    );
  }
}
