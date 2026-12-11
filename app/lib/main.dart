import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ytmusic_client/app.dart';
import 'package:ytmusic_client/features/player/infrastructure/platform_playback.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/player/presentation/system_control_texts.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';
import 'package:ytmusic_client/features/settings/infrastructure/preferences_settings_store.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  preparePlayback();
  // Lus avant la première image : elle a déjà la bonne langue et le bon thème.
  final settingsStore = PreferencesSettingsStore(SharedPreferencesAsync());
  final settings = await settingsStore.load();
  final controls = await openSystemControls(
    systemControlTextsFor(_preferredLocales(settings)),
  );
  runApp(
    ProviderScope(
      overrides: [
        systemMediaControlsProvider.overrideWithValue(controls),
        settingsStoreProvider.overrideWithValue(settingsStore),
        initialDisplaySettingsProvider.overrideWithValue(settings),
      ],
      child: const YtMusicApp(),
    ),
  );
}

/// Langue choisie dans l'app d'abord, puis celles du système.
List<Locale> _preferredLocales(DisplaySettings settings) {
  final chosen = settings.language;
  return [
    if (chosen != null) Locale(chosen.languageCode, chosen.countryCode),
    ...WidgetsBinding.instance.platformDispatcher.locales,
  ];
}
