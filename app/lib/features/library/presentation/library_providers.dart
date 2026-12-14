import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/library/application/sync_library.dart';
import 'package:ytmusic_client/features/library/application/watch_library.dart';
import 'package:ytmusic_client/features/library/domain/kept_library.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_kept_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_library_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_library.dart';

/// Bibliothèque gardée : dans la base chiffrée de l'espace du compte, ou en
/// mémoire le temps de la session sans espace (web).
final keptLibraryProvider = Provider<KeptLibrary>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? MemoryKeptLibrary() : DriftKeptLibrary(db);
});

/// Bibliothèque du compte, synchronisée avec le client HTTP authentifié.
final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => HttpLibraryRepository(
    ref.watch(authenticatedApiClientProvider),
    ref.watch(keptLibraryProvider),
    ref.watch(clockProvider),
  ),
);

/// Synchronisation de la bibliothèque avec le compte.
final syncLibraryProvider = Provider<SyncLibrary>(
  (ref) => SyncLibrary(ref.watch(libraryRepositoryProvider)),
);

/// Bibliothèque gardée sur l'appareil, telle qu'à la dernière
/// synchronisation ; `null` tant qu'aucune n'a abouti.
final StreamProvider<Library?> libraryProvider =
    StreamProvider.autoDispose<Library?>(
      (ref) => WatchLibrary(ref.watch(libraryRepositoryProvider))(),
    );
