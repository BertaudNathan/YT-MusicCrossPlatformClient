import 'package:ytmusic_client/features/player/domain/queue_panel_store.dart';

/// Le temps de la session, sans espace local (web).
final class MemoryQueuePanelStore implements QueuePanelStore {
  bool _open = false;

  @override
  Future<bool> isOpen() async => _open;

  @override
  Future<void> setOpen({required bool open}) async => _open = open;
}
