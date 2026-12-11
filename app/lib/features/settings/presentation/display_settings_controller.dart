import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ytmusic_client/features/settings/domain/app_locale.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';
import 'package:ytmusic_client/features/settings/domain/settings_store.dart';
import 'package:ytmusic_client/features/settings/infrastructure/preferences_settings_store.dart';

/// Où sont gardés les réglages d'affichage de l'appareil (ADR 0014).
final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => PreferencesSettingsStore(SharedPreferencesAsync()),
);

/// Réglages lus avant le lancement (`main`) : la première image a déjà la
/// bonne langue et le bon thème.
final initialDisplaySettingsProvider = Provider<DisplaySettings>(
  (ref) => const DisplaySettings(),
);

/// Réglages d'affichage en vigueur.
final NotifierProvider<DisplaySettingsController, DisplaySettings>
displaySettingsProvider =
    NotifierProvider<DisplaySettingsController, DisplaySettings>(
      DisplaySettingsController.new,
    );

/// Applique chaque réglage tout de suite, puis l'enregistre. S'il ne peut pas
/// l'être, il vaut jusqu'à la fermeture de l'app.
class DisplaySettingsController extends Notifier<DisplaySettings> {
  @override
  DisplaySettings build() => ref.watch(initialDisplaySettingsProvider);

  /// [language], ou `null` pour suivre le système (US-SETTINGS-01).
  Future<void> chooseLanguage(AppLocale? language) =>
      _apply(state.withLanguage(language));

  /// US-SETTINGS-02.
  Future<void> chooseTheme(ThemeChoice theme) => _apply(state.withTheme(theme));

  /// US-SETTINGS-03.
  Future<void> reduceMotion({required bool reduce}) =>
      _apply(state.withReduceMotion(reduce: reduce));

  Future<void> _apply(DisplaySettings settings) async {
    state = settings;
    await ref.read(settingsStoreProvider).save(settings);
  }
}
