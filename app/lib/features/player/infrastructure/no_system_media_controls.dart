import 'package:ytmusic_client/features/player/domain/system_media_controls.dart';

/// Pas de contrôles du système : tests, web (lecture non disponible), ou
/// plateforme qui les a refusés au lancement.
final class NoSystemMediaControls implements SystemMediaControls {
  const new();

  @override
  Stream<MediaCommand> get commands => const Stream.empty();

  @override
  void show(NowPlaying nowPlaying) {}

  @override
  void clear() {}
}
