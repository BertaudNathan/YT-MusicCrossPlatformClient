import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ytmusic_client/app.dart';
import 'package:ytmusic_client/core/infrastructure/artwork_cache.dart';
import 'package:ytmusic_client/core/ui/web_semantics.dart';
import 'package:ytmusic_client/features/auth/presentation/artwork_cache_providers.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/platform_downloads.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_notice_platform.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_notice_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/player/infrastructure/platform_playback.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/player/presentation/system_control_texts.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';
import 'package:ytmusic_client/features/settings/domain/settings_store.dart';
import 'package:ytmusic_client/features/settings/infrastructure/preferences_settings_store.dart';
import 'package:ytmusic_client/features/settings/presentation/audio_quality_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/continue_with_radio_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/download_settings_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/lyrics_follow_controller.dart';

Future<void> main() async {
  keepWebSemantics(WidgetsFlutterBinding.ensureInitialized(), isWeb: kIsWeb);
  preparePlayback();
  // Lus avant la première image : elle a déjà la bonne langue et le bon thème,
  // et le premier titre la bonne qualité.
  final settingsStore = PreferencesSettingsStore(SharedPreferencesAsync());
  final settings = await settingsStore.load();
  final listening = await _listeningChoices(settingsStore);
  final locales = _preferredLocales(settings);
  final controls = await openSystemControls(systemControlTextsFor(locales));
  runApp(
    ProviderScope(
      overrides: [
        systemMediaControlsProvider.overrideWithValue(controls),
        settingsStoreProvider.overrideWithValue(settingsStore),
        initialDisplaySettingsProvider.overrideWithValue(settings),
        ...listening,
        downloadPlatformProvider.overrideWithValue(platformDownloads()),
        downloadNotificationsProvider.overrideWithValue(
          downloadNotificationsFor(locales),
        ),
        // Le navigateur garde déjà les images du web.
        if (!kIsWeb) artworkCacheProvider.overrideWithValue(DiskArtworkCache()),
      ],
      child: const YtMusicApp(),
    ),
  );
}

/// Choix de lecture et de téléchargement enregistrés sur l'appareil.
Future<List<Override>> _listeningChoices(SettingsStore store) async => [
  initialAudioQualityProvider.overrideWithValue(await store.loadAudioQuality()),
  initialDownloadSettingsProvider.overrideWithValue(
    await store.loadDownloadSettings(),
  ),
  initialContinueWithRadioProvider.overrideWithValue(
    await store.loadContinueWithRadio(),
  ),
  initialLyricsFollowProvider.overrideWithValue(await store.loadLyricsFollow()),
];

/// Langue choisie dans l'app d'abord, puis celles du système.
List<Locale> _preferredLocales(DisplaySettings settings) {
  final chosen = settings.language;
  return [
    if (chosen != null) Locale(chosen.languageCode, chosen.countryCode),
    ...WidgetsBinding.instance.platformDispatcher.locales,
  ];
}
