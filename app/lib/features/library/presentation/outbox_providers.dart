import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/domain/outbox_replay.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/drift_outbox.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/library/domain/playlist_creation.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/domain/track_rating.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_playlist_creation_sender.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_playlist_edit_sender.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_rating_sender.dart';
import 'package:ytmusic_client/features/library/infrastructure/refreshing_edit_sender.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';

/// File d'envoi des modifications : dans la base chiffrée de l'espace du
/// compte, ou en mémoire le temps de la session sans espace (web).
final outboxProvider = Provider<Outbox>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? MemoryOutbox() : DriftOutbox(db);
});

/// Qui envoie chaque genre de modification, avec le client authentifié.
final changeSendersProvider = Provider<Map<String, ChangeSender>>(
  (ref) => {
    for (final operation in [
      playlistUpdateOperation,
      playlistDeletionOperation,
      playlistAdditionOperation,
      playlistRemovalOperation,
      playlistMoveOperation,
    ])
      operation: RefreshingEditSender(
        HttpPlaylistEditSender(ref.watch(authenticatedApiClientProvider)),
        ref.watch(playlistRepositoryProvider),
      ),
    trackRatingOperation: HttpRatingSender(
      ref.watch(authenticatedApiClientProvider),
    ),
    playlistCreationOperation: HttpPlaylistCreationSender(
      ref.watch(authenticatedApiClientProvider),
      ref.watch(keptLibraryProvider),
      ref.watch(keptPlaylistImagesProvider),
    ),
  },
);

/// Toutes les modifications pas encore envoyées, échouées comprises, dans
/// l'ordre (US-OFFLINE-06).
final StreamProvider<List<PendingChange>> pendingChangesProvider =
    StreamProvider.autoDispose<List<PendingChange>>(
      (ref) => ref.watch(outboxProvider).watch(),
    );

/// Rejeu de la file d'envoi, gardé le temps de la session du compte : un
/// nouvel essai est prévu tant qu'une modification attend.
final NotifierProvider<OutboxReplayController, void> outboxReplayProvider =
    NotifierProvider<OutboxReplayController, void>(OutboxReplayController.new);

/// Rejoue la file à la demande (modification, synchronisation), quand le
/// serveur répond de nouveau ou au lancement, et au prochain essai prévu ;
/// jamais deux rejeux à la fois.
class OutboxReplayController extends Notifier<void> {
  Timer? _timer;
  var _running = false;
  var _again = false;

  @override
  void build() {
    ref
      ..watch(outboxProvider)
      ..listen(connectivityStatusProvider, (previous, next) {
        final back = next.value == ConnectivityStatus.online;
        if (back && previous?.value != ConnectivityStatus.online) {
          unawaited(replay());
        }
      })
      ..onDispose(() => _timer?.cancel());
  }

  /// Envoie ce qui peut l'être maintenant.
  Future<void> replay() async {
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    _timer?.cancel();
    final DateTime? next;
    try {
      next = await _replayAll();
    } finally {
      // Même interrompu (base fermée), un rejeu ne bloque pas les suivants.
      _running = false;
    }
    if (next != null && ref.mounted) _retryAt(next);
  }

  Future<DateTime?> _replayAll() async {
    DateTime? next;
    do {
      _again = false;
      next = await ReplayOutbox(
        ref.read(outboxProvider),
        ref.read(changeSendersProvider),
        ref.read(clockProvider),
      )();
    } while (_again && ref.mounted);
    return next;
  }

  void _retryAt(DateTime next) {
    final wait = next.difference(ref.read(clockProvider).now());
    _timer = Timer(wait, () => unawaited(replay()));
  }
}
