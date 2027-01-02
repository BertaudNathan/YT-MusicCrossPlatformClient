import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/player/domain/player_panel_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/drift_player_panel_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/memory_player_panel_store.dart';

/// Où est gardé le panneau ouvert : réglages de l'espace du compte, ou
/// mémoire sans espace (web).
final playerPanelStoreProvider = Provider<PlayerPanelStore>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? MemoryPlayerPanelStore() : DriftPlayerPanelStore(db);
});

/// Panneau ouvert du lecteur plein écran, `null` si aucun.
final NotifierProvider<PlayerPanelController, PlayerPanel?>
playerPanelProvider = NotifierProvider<PlayerPanelController, PlayerPanel?>(
  PlayerPanelController.new,
);

/// Ouvre ou ferme les panneaux du lecteur, et s'en souvient.
class PlayerPanelController extends Notifier<PlayerPanel?> {
  // Un choix fait avant la lecture de l'état enregistré l'emporte.
  bool _chosen = false;

  @override
  PlayerPanel? build() {
    _chosen = false;
    unawaited(_load(ref.watch(playerPanelStoreProvider)));
    return null;
  }

  /// Ouvre [panel], à la place d'un autre, ou le ferme s'il est ouvert.
  void toggle(PlayerPanel panel) => _show(state == panel ? null : panel);

  /// Ferme le panneau ouvert, s'il y en a un.
  void close() => _show(null);

  void _show(PlayerPanel? panel) {
    _chosen = true;
    state = panel;
    unawaited(ref.read(playerPanelStoreProvider).save(panel));
  }

  Future<void> _load(PlayerPanelStore store) async {
    final opened = await store.opened();
    if (ref.mounted && !_chosen) state = opened;
  }
}
