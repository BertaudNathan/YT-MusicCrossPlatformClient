import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/infrastructure/network_kind.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';

/// Réseau de l'appareil (`connectivity_plus`), remplacé dans les tests.
final networkKindProvider = StreamProvider<NetworkKind>(
  (ref) => networkKinds(Connectivity()),
);

/// Qualités lues avant le lancement (`main`) : le premier titre a déjà la
/// bonne.
final initialAudioQualityProvider = Provider<AudioQualityChoices>(
  (ref) => const AudioQualityChoices(),
);

/// Qualité choisie pour chaque réseau (US-PLAYER-05).
final NotifierProvider<AudioQualityController, AudioQualityChoices>
audioQualityChoicesProvider =
    NotifierProvider<AudioQualityController, AudioQualityChoices>(
      AudioQualityController.new,
    );

/// Qualité à demander maintenant : celle du réseau du moment. Un réseau
/// encore inconnu compte comme le Wi-Fi.
final currentAudioQualityProvider = Provider<AudioQuality>((ref) {
  final network = ref.watch(networkKindProvider).value ?? NetworkKind.unmetered;
  return ref.watch(audioQualityChoicesProvider).on(network);
});

/// Applique chaque choix tout de suite, puis l'enregistre sur l'appareil.
/// S'il ne peut pas l'être, il vaut jusqu'à la fermeture de l'app.
class AudioQualityController extends Notifier<AudioQualityChoices> {
  @override
  AudioQualityChoices build() => ref.watch(initialAudioQualityProvider);

  /// Qualité en Wi-Fi ou Ethernet.
  Future<void> chooseUnmetered(AudioQuality quality) =>
      _apply(state.withUnmetered(quality));

  /// Qualité en données mobiles.
  Future<void> chooseMobile(AudioQuality quality) =>
      _apply(state.withMobile(quality));

  Future<void> _apply(AudioQualityChoices choices) async {
    state = choices;
    await ref.read(settingsStoreProvider).saveAudioQuality(choices);
  }
}
