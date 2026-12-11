import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/app.dart';
import 'package:ytmusic_client/features/player/infrastructure/platform_playback.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/player/presentation/system_control_texts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  preparePlayback();
  final controls = await openSystemControls(
    systemControlTextsFor(WidgetsBinding.instance.platformDispatcher.locales),
  );
  runApp(
    ProviderScope(
      overrides: [systemMediaControlsProvider.overrideWithValue(controls)],
      child: const YtMusicApp(),
    ),
  );
}
