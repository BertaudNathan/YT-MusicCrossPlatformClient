import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';

/// Choix lu avant le lancement (`main`).
final initialLyricsFollowProvider = Provider<bool>((ref) => true);

/// Les paroles minutées défilent-elles avec la musique (US-LYRICS-02) ?
final NotifierProvider<LyricsFollowController, bool> lyricsFollowProvider =
    NotifierProvider<LyricsFollowController, bool>(LyricsFollowController.new);

/// Applique le choix tout de suite, puis l'enregistre sur l'appareil. S'il ne
/// peut pas l'être, il vaut jusqu'à la fermeture de l'app.
class LyricsFollowController extends Notifier<bool> {
  @override
  bool build() => ref.watch(initialLyricsFollowProvider);

  Future<void> choose({required bool on}) async {
    state = on;
    await ref.read(settingsStoreProvider).saveLyricsFollow(on: on);
  }
}
