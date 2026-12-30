import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/stats/domain/listening_retention.dart';
import 'package:ytmusic_client/features/stats/infrastructure/drift_listening_retention_store.dart';

/// Où est gardée la durée du compte connecté ; `null` sans espace (web,
/// ouverture en cours).
final listeningRetentionStoreProvider = Provider<ListeningRetentionStore?>((
  ref,
) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? null : DriftListeningRetentionStore(db);
});

/// Durée de conservation du compte connecté ; `null` tant qu'elle n'est pas
/// lue : rien ne doit alors être supprimé.
final NotifierProvider<ListeningRetentionController, ListeningRetention?>
listeningRetentionProvider =
    NotifierProvider<ListeningRetentionController, ListeningRetention?>(
      ListeningRetentionController.new,
    );

class ListeningRetentionController extends Notifier<ListeningRetention?> {
  @override
  ListeningRetention? build() {
    final store = ref.watch(listeningRetentionStoreProvider);
    if (store != null) unawaited(_load(store));
    return null;
  }

  /// Enregistre [retention] dans [store], puis l'applique s'il est encore
  /// celui du compte connecté ; rend `false` si rien n'a été enregistré.
  Future<bool> choose(
    ListeningRetention retention,
    ListeningRetentionStore store,
  ) async {
    final saved = await store
        .save(retention)
        .then((_) => true)
        .onError((_, _) => false);
    if (saved && _isCurrent(store)) state = retention;
    return saved;
  }

  Future<void> _load(ListeningRetentionStore store) async {
    final ListeningRetention retention;
    try {
      retention = await store.load();
      // Une base fermée lève une StateError, pas une Exception.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      return;
    }
    if (_isCurrent(store) && state == null) state = retention;
  }

  bool _isCurrent(ListeningRetentionStore store) =>
      ref.mounted && ref.read(listeningRetentionStoreProvider) == store;
}
