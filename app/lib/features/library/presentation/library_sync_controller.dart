import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';

/// Synchronisation en cours, et échec de la dernière s'il y en a eu un.
typedef LibrarySyncState = ({bool syncing, LibraryFailure? failure});

/// Synchronisation de la bibliothèque, liée à sa page : l'ouvrir la lance.
final NotifierProvider<LibrarySyncController, LibrarySyncState>
librarySyncProvider =
    NotifierProvider.autoDispose<LibrarySyncController, LibrarySyncState>(
      LibrarySyncController.new,
    );

/// Met la bibliothèque à jour à l'ouverture de sa page et à la demande
/// (US-LIBRARY-01). Un échec laisse la bibliothèque gardée affichée.
class LibrarySyncController extends Notifier<LibrarySyncState> {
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
    final result = await ref.read(syncLibraryProvider)();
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
