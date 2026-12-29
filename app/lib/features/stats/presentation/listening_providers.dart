import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/change_ids.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/stats/application/listening_recorder.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/domain/listening_store.dart';
import 'package:ytmusic_client/features/stats/infrastructure/drift_listening_store.dart';
import 'package:ytmusic_client/features/stats/infrastructure/memory_listening_store.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';

/// Historique d'écoute du compte connecté : base de son espace, ou mémoire
/// sans espace (web). Propre à chaque compte (US-AUTH-07).
final listeningStoreProvider = Provider<ListeningStore>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? MemoryListeningStore() : DriftListeningStore(db);
});

/// Temps qui passe, insensible aux changements d'heure ; remplacé dans les
/// tests.
final listeningTimeProvider = Provider<Duration Function()>((ref) {
  final watch = Stopwatch()..start();
  return () => watch.elapsed;
});

/// Enregistre les écoutes du compte connecté (US-STATS-02) s'il l'a accepté
/// (US-PRIVACY-02). Celles des années qui ne sont plus gardées sont
/// supprimées dans tous les cas.
final listeningRecorderProvider = Provider<void>((ref) {
  final store = ref.watch(listeningStoreProvider);
  final clock = ref.watch(clockProvider);
  unawaited(_removeOldYears(store, clock));
  final consent = ref.watch(listeningConsentProvider);
  if (consent != ListeningConsent.allowed) return;
  final recorder = ListeningRecorder(
    ref.watch(playbackSessionProvider),
    store,
    clock: clock,
    elapsed: ref.watch(listeningTimeProvider),
    utcOffsetOf: _utcOffsetOf,
    newId: newCreationKey,
  );
  ref.onDispose(() => unawaited(recorder.dispose()));
});

/// Cesse d'enregistrer les écoutes et, avec `erase`, supprime celles déjà
/// gardées ; rend `false` si l'un des deux a échoué.
typedef StopListening = Future<bool> Function({required bool erase});

final stopListeningProvider = Provider<StopListening>(
  (ref) => ({required erase}) async {
    final store = ref.read(listeningStoreProvider);
    final saving = ref.read(listeningConsentProvider.notifier).refuse();
    // Arrêté dès maintenant : l'écoute en cours est enregistrée avant
    // l'effacement, pas après.
    ref.read(listeningRecorderProvider);
    final erased =
        !erase ||
        await store.clear().then((_) => true).onError((_, _) => false);
    return await saving && erased;
  },
);

/// Un échec (base fermée entre-temps) attend le prochain lancement.
Future<void> _removeOldYears(ListeningStore store, Clock clock) {
  final year = localYearOf(clock.now());
  return store.removeBefore(firstKeptYear(year)).onError((_, _) {});
}

/// Date et heure de l'appareil à l'instant [utc].
DateTime localTimeOf(DateTime utc) => utc.add(_utcOffsetOf(utc));

/// Année civile sur l'appareil à l'instant [utc].
int localYearOf(DateTime utc) => localTimeOf(utc).year;

Duration _utcOffsetOf(DateTime utc) => utc.toLocal().timeZoneOffset;
