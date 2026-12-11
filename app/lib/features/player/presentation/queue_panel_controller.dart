import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/player/domain/queue_panel_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/drift_queue_panel_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/memory_queue_panel_store.dart';

/// Où est gardé l'état du panneau : réglages de l'espace du compte, ou
/// mémoire sans espace (web).
final queuePanelStoreProvider = Provider<QueuePanelStore>((ref) {
  final space = ref.watch(openSpaceProvider).value;
  if (space case Success(value: final db)) return DriftQueuePanelStore(db);
  return MemoryQueuePanelStore();
});

/// Panneau de la file du lecteur plein écran ouvert ?
final NotifierProvider<QueuePanelController, bool> queuePanelOpenProvider =
    NotifierProvider<QueuePanelController, bool>(QueuePanelController.new);

/// Ouvre ou ferme le panneau de la file, et s'en souvient.
class QueuePanelController extends Notifier<bool> {
  // Un choix fait avant la lecture de l'état enregistré l'emporte.
  bool _chosen = false;

  @override
  bool build() {
    _chosen = false;
    unawaited(_load(ref.watch(queuePanelStoreProvider)));
    return false;
  }

  /// Ouvre le panneau s'il est fermé, et inversement.
  void toggle() {
    _chosen = true;
    state = !state;
    unawaited(ref.read(queuePanelStoreProvider).setOpen(open: state));
  }

  Future<void> _load(QueuePanelStore store) async {
    final open = await store.isOpen();
    if (ref.mounted && !_chosen) state = open;
  }
}
