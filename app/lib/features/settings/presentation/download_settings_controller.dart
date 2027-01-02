import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/download_quota.dart';
import 'package:ytmusic_client/core/domain/download_settings.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';

/// Choix lus avant le lancement (`main`) : le premier téléchargement suit
/// déjà les bons.
final initialDownloadSettingsProvider = Provider<DownloadSettings>(
  (ref) => const DownloadSettings(),
);

/// Réseau et qualité des téléchargements (US-OFFLINE-03).
final NotifierProvider<DownloadSettingsController, DownloadSettings>
downloadSettingsProvider =
    NotifierProvider<DownloadSettingsController, DownloadSettings>(
      DownloadSettingsController.new,
    );

/// Applique chaque choix tout de suite, puis l'enregistre sur l'appareil.
/// S'il ne peut pas l'être, il vaut jusqu'à la fermeture de l'app.
class DownloadSettingsController extends Notifier<DownloadSettings> {
  @override
  DownloadSettings build() => ref.watch(initialDownloadSettingsProvider);

  /// Télécharger en Wi-Fi seulement, ou sur tout réseau.
  Future<void> chooseWifiOnly({required bool only}) =>
      _apply(state.withWifiOnly(only: only));

  /// Qualité des titres téléchargés ensuite.
  Future<void> chooseQuality(AudioQuality quality) =>
      _apply(state.withQuality(quality));

  /// Place que les téléchargements peuvent occuper (US-OFFLINE-04).
  Future<void> chooseQuota(DownloadQuota quota) =>
      _apply(state.withQuota(quota));

  /// Télécharger les paroles avec les titres, ou non (US-LYRICS-03).
  Future<void> chooseLyrics({required bool on}) =>
      _apply(state.withLyrics(on: on));

  Future<void> _apply(DownloadSettings settings) async {
    state = settings;
    await ref.read(settingsStoreProvider).saveDownloadSettings(settings);
  }
}
