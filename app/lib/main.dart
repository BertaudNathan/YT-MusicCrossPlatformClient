import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/app.dart';
import 'package:ytmusic_client/features/player/infrastructure/platform_playback.dart';

void main() {
  preparePlayback();
  runApp(const ProviderScope(child: YtMusicApp()));
}
