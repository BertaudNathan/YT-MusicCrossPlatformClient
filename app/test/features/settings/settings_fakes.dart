import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';
import 'package:ytmusic_client/features/settings/domain/settings_store.dart';

/// Réglages gardés en mémoire ; [failing] simule un enregistrement impossible.
final class FakeSettingsStore implements SettingsStore {
  new([this.saved = const DisplaySettings()]);

  DisplaySettings saved;
  bool failing = false;

  @override
  Future<DisplaySettings> load() async => saved;

  @override
  Future<Result<void, SettingsNotSavedFailure>> save(
    DisplaySettings settings,
  ) async {
    if (failing) return const Err(SettingsNotSavedFailure());
    saved = settings;
    return const Success(null);
  }
}
