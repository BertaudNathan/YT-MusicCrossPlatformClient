import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/player/domain/player_panel_store.dart';

/// Dans les réglages de l'espace du compte (ADR 0006).
final class DriftPlayerPanelStore implements PlayerPanelStore {
  const new(this._db);

  // Nom et valeur `true` d'avant les paroles, quand seule la file avait un
  // panneau.
  static const _name = 'player_queue_panel_open';
  static const _queueOpen = 'true';

  final SpaceDatabase _db;

  @override
  Future<PlayerPanel?> opened() async {
    final saved = await _db.setting(_name);
    return saved == _queueOpen
        ? PlayerPanel.queue
        : PlayerPanel.values.asNameMap()[saved];
  }

  @override
  Future<void> save(PlayerPanel? opened) =>
      _db.saveSetting(_name, opened?.name ?? 'none');
}
