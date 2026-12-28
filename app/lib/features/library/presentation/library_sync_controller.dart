import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';

/// Synchronisation en cours, et échec de la dernière s'il y en a eu un.
typedef LibrarySyncState = ({bool syncing, LibraryFailure? failure});

/// Synchronisation de la bibliothèque, liée à sa page : l'ouvrir la lance.
final NotifierProvider<LibrarySyncController, LibrarySyncState>
librarySyncProvider =
    NotifierProvider.autoDispose<LibrarySyncController, LibrarySyncState>(
      LibrarySyncController.new,
    );

/// Synchronisation d'une playlist, liée à sa page : l'ouvrir la lance si elle
/// n'a pas été synchronisée depuis 24 heures.
final NotifierProviderFamily<
  PlaylistSyncController,
  LibrarySyncState,
  LibraryId
>
playlistSyncProvider = NotifierProvider.autoDispose
    .family<PlaylistSyncController, LibrarySyncState, LibraryId>(
      PlaylistSyncController.new,
    );

/// Met à jour ce que montre une page à son ouverture et à la demande. Un
/// échec laisse affiché ce qui est gardé.
abstract class SyncController extends Notifier<LibrarySyncState> {
  /// La synchronisation elle-même.
  Future<Result<Object, LibraryFailure>> run();

  @override
  LibrarySyncState build() {
    unawaited(Future.microtask(sync));
    return (syncing: true, failure: null);
  }

  /// Synchronise maintenant, sauf si une synchronisation est déjà lancée.
  Future<void> sync() async {
    if (_running) return;
    _running = true;
    state = (syncing: true, failure: null);
    final result = await run();
    _running = false;
    if (!ref.mounted) return;
    state = (
      syncing: false,
      failure: switch (result) {
        Err(:final failure) => failure,
        Success() => null,
      },
    );
  }

  var _running = false;
}

/// Synchronise la bibliothèque (US-LIBRARY-01), après avoir envoyé les
/// modifications en attente : le compte les connaît alors déjà.
class LibrarySyncController extends SyncController {
  @override
  Future<Result<Object, LibraryFailure>> run() async {
    await ref.read(outboxReplayProvider.notifier).replay();
    return await ref.read(syncLibraryProvider)();
  }
}

/// Synchronise la playlist [id] (US-PLAYLIST-06).
class PlaylistSyncController extends SyncController {
  new(this.id);

  final LibraryId id;

  @override
  LibrarySyncState build() {
    unawaited(Future.microtask(_open));
    return (syncing: false, failure: null);
  }

  Future<void> _open() async {
    final recent = await ref.read(isPlaylistRecentProvider)(id);
    if (!recent && ref.mounted) await sync();
  }

  @override
  Future<Result<Object, LibraryFailure>> run() =>
      ref.read(syncPlaylistProvider)(id);
}
