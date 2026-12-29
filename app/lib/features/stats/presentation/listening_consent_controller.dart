import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/infrastructure/drift_listening_consent_store.dart';

/// Où est gardé le choix du compte connecté ; `null` sans espace (web,
/// ouverture en cours) : rien n'est alors ni demandé ni enregistré.
final listeningConsentStoreProvider = Provider<ListeningConsentStore?>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? null : DriftListeningConsentStore(db);
});

/// Choix du compte connecté pour son historique d'écoute.
final NotifierProvider<ListeningConsentController, ListeningConsent>
listeningConsentProvider =
    NotifierProvider<ListeningConsentController, ListeningConsent>(
      ListeningConsentController.new,
    );

/// Applique le choix tout de suite, puis l'enregistre. S'il ne peut pas
/// l'être, il vaut jusqu'à la fermeture de l'app.
class ListeningConsentController extends Notifier<ListeningConsent> {
  @override
  ListeningConsent build() {
    final store = ref.watch(listeningConsentStoreProvider);
    if (store != null) unawaited(_load(store));
    return ListeningConsent.unavailable;
  }

  /// Enregistre l'historique ; rend `false` si le choix n'a pas pu être gardé.
  Future<bool> allow() => _choose(allowed: true);

  /// N'enregistre plus rien ; rend `false` si le choix n'a pas pu être gardé.
  Future<bool> refuse() => _choose(allowed: false);

  Future<bool> _choose({required bool allowed}) async {
    final store = ref.read(listeningConsentStoreProvider);
    if (store == null) return false;
    state = ListeningConsent.of(allowed: allowed);
    return await store
        .save(allowed: allowed)
        .then((_) => true)
        .onError((_, _) => false);
  }

  /// Un choix illisible (base fermée entre-temps) n'autorise rien.
  Future<void> _load(ListeningConsentStore store) async {
    final ListeningConsent consent;
    try {
      consent = ListeningConsent.of(allowed: await store.load());
      // Une base fermée lève une StateError, pas une Exception.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      return;
    }
    final current =
        ref.mounted && ref.read(listeningConsentStoreProvider) == store;
    if (current && state == ListeningConsent.unavailable) state = consent;
  }
}
