import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/player/domain/queue_panel_store.dart';

/// Dans les réglages de l'espace du compte (ADR 0006).
final class DriftQueuePanelStore implements QueuePanelStore {
  const new(this._db);

  static const _name = 'player_queue_panel_open';

  final SpaceDatabase _db;

  @override
  Future<bool> isOpen() async => await _db.setting(_name) == 'true';

  @override
  Future<void> setOpen({required bool open}) =>
      _db.saveSetting(_name, open.toString());
}
