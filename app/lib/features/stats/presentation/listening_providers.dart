import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/change_ids.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/other_spaces_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/stats/application/erase_listening.dart';
import 'package:ytmusic_client/features/stats/application/listening_recorder.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/domain/listening_retention.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';
import 'package:ytmusic_client/features/stats/domain/listening_store.dart';
import 'package:ytmusic_client/features/stats/infrastructure/drift_listening_store.dart';
import 'package:ytmusic_client/features/stats/infrastructure/memory_listening_store.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_retention_controller.dart';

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
/// supprimées dans tous les cas, dès que la durée choisie est connue.
final listeningRecorderProvider = Provider<ListeningRecorder?>((ref) {
  final store = ref.watch(listeningStoreProvider);
  final clock = ref.watch(clockProvider);
  // Écoutée, pas surveillée : changer de durée ne coupe pas l'écoute en cours.
  ref.listen(listeningRetentionProvider, fireImmediately: true, (before, now) {
    if (now == null) return;
    if (before == null) unawaited(_purge(store, clock, now));
    // Vaut aussi pour l'espace entier, s'il n'est plus rouvert.
    unawaited(ref.read(keepSpaceForProvider)(now.years));
  });
  final consent = ref.watch(listeningConsentProvider);
  if (consent != ListeningConsent.allowed) return null;
  final recorder = ListeningRecorder(
    ref.watch(playbackSessionProvider),
    store,
    clock: clock,
    elapsed: ref.watch(listeningTimeProvider),
    utcOffsetOf: _utcOffsetOf,
    newId: newCreationKey,
  );
  ref.onDispose(() => unawaited(recorder.dispose()));
  return recorder;
});

/// Suppression d'écoutes du compte connecté (US-PRIVACY-04).
final eraseListeningProvider = Provider<EraseListening>(
  (ref) => EraseListening(
    ref.watch(listeningStoreProvider),
    ref.watch(listeningRecorderProvider),
  ),
);

/// Cesse d'enregistrer les écoutes et, avec `erase`, supprime celles déjà
/// gardées ; rend `false` si l'un des deux a échoué.
typedef StopListening = Future<bool> Function({required bool erase});

final stopListeningProvider = Provider<StopListening>(
  (ref) => ({required erase}) async {
    final saving = ref.read(listeningConsentProvider.notifier).refuse();
    // Arrêté dès maintenant : l'écoute en cours est enregistrée avant
    // l'effacement, pas après.
    final eraser = ref.read(eraseListeningProvider);
    final erased = !erase || await eraser(const EveryListen());
    return await saving && erased;
  },
);

/// Issue d'un changement de durée de conservation.
enum RetentionOutcome {
  applied,

  /// Rien n'a changé.
  notSaved,

  /// Durée enregistrée, mais les écoutes trop anciennes sont encore là : elles
  /// partiront au prochain lancement.
  notErased,
}

/// Change la durée de conservation du compte connecté (US-PRIVACY-05) et
/// supprime aussitôt ce qui la dépasse.
typedef KeepListening = Future<RetentionOutcome> Function(
  ListeningRetention retention,
);

final keepListeningProvider = Provider<KeepListening>((ref) {
  final store = ref.watch(listeningRetentionStoreProvider);
  final erase = ref.watch(eraseListeningProvider);
  final clock = ref.watch(clockProvider);
  final controller = ref.watch(listeningRetentionProvider.notifier);
  return (retention) async {
    // Enregistrée d'abord : rien n'est supprimé pour un choix perdu.
    if (store == null || !await controller.choose(retention, store)) {
      return RetentionOutcome.notSaved;
    }
    final expired = retention.expiredIn(localYearOf(clock.now()));
    return await erase(expired)
        ? RetentionOutcome.applied
        : RetentionOutcome.notErased;
  };
});

/// Un échec (base fermée entre-temps) attend le prochain lancement.
Future<void> _purge(
  ListeningStore store,
  Clock clock,
  ListeningRetention retention,
) => store
    .erase(retention.expiredIn(localYearOf(clock.now())))
    .onError((_, _) {});

/// Date et heure de l'appareil à l'instant [utc].
DateTime localTimeOf(DateTime utc) => utc.add(_utcOffsetOf(utc));

/// Année civile sur l'appareil à l'instant [utc].
int localYearOf(DateTime utc) => localTimeOf(utc).year;

Duration _utcOffsetOf(DateTime utc) => utc.toLocal().timeZoneOffset;
