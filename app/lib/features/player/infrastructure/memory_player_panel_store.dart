import 'package:ytmusic_client/features/player/domain/player_panel_store.dart';

/// Le temps de la session, sans espace local (web).
final class MemoryPlayerPanelStore implements PlayerPanelStore {
  PlayerPanel? _opened;

  @override
  Future<PlayerPanel?> opened() async => _opened;

  @override
  Future<void> save(PlayerPanel? opened) async => _opened = opened;
}
