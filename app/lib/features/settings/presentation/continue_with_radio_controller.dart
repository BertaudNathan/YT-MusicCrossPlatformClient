import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';

/// Choix lu avant le lancement (`main`).
final initialContinueWithRadioProvider = Provider<bool>((ref) => true);

/// La lecture continue-t-elle avec une radio quand la file est finie
/// (US-QUEUE-05) ?
final NotifierProvider<ContinueWithRadioController, bool>
continueWithRadioProvider = NotifierProvider<ContinueWithRadioController, bool>(
  ContinueWithRadioController.new,
);

/// Applique le choix tout de suite, puis l'enregistre sur l'appareil. S'il ne
/// peut pas l'être, il vaut jusqu'à la fermeture de l'app.
class ContinueWithRadioController extends Notifier<bool> {
  @override
  bool build() => ref.watch(initialContinueWithRadioProvider);

  Future<void> choose({required bool on}) async {
    state = on;
    await ref.read(settingsStoreProvider).saveContinueWithRadio(on: on);
  }
}
