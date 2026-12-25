import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/library/application/open_playlist.dart';
import 'package:ytmusic_client/features/library/application/sync_library.dart';
import 'package:ytmusic_client/features/library/application/watch_library.dart';
import 'package:ytmusic_client/features/library/domain/kept_library.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlists.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/library_repository.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';
import 'package:ytmusic_client/features/library/domain/playlist_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_kept_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_kept_playlists.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_library_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_playlist_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlists.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_image_picker.dart';
import 'package:ytmusic_client/features/library/infrastructure/square_image_cropper.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_edit_providers.dart';
import 'package:ytmusic_client/features/library/presentation/rating_providers.dart';

/// Bibliothèque gardée : dans la base chiffrée de l'espace du compte, ou en
/// mémoire le temps de la session sans espace (web).
final keptLibraryProvider = Provider<KeptLibrary>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? MemoryKeptLibrary() : DriftKeptLibrary(db);
});

/// Images des playlists choisies sur l'appareil, dans l'espace du compte.
final keptPlaylistImagesProvider = Provider<KeptPlaylistImages>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? MemoryKeptPlaylistImages() : DriftKeptPlaylistImages(db);
});

/// Images gardées sur l'appareil, par playlist.
final StreamProvider<Map<LibraryId, PlaylistImage>> playlistImagesProvider =
    StreamProvider.autoDispose<Map<LibraryId, PlaylistImage>>(
      (ref) => ref.watch(keptPlaylistImagesProvider).watch(),
    );

/// Bibliothèque du compte, synchronisée avec le client HTTP authentifié ;
/// les titres aimés et les playlists modifiées pas encore envoyés y restent.
final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => HttpLibraryRepository(
    ref.watch(authenticatedApiClientProvider),
    ref.watch(keptLibraryProvider),
    ref.watch(clockProvider),
    ratings: ref.watch(trackRatingsProvider),
    edits: ref.watch(playlistEditsProvider),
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

/// Playlists ouvertes : dans la base chiffrée de l'espace du compte, ou en
/// mémoire le temps de la session sans espace (web).
final keptPlaylistsProvider = Provider<KeptPlaylists>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? MemoryKeptPlaylists() : DriftKeptPlaylists(db);
});

/// Playlists du compte, synchronisées avec le client HTTP authentifié.
final playlistRepositoryProvider = Provider<PlaylistRepository>(
  (ref) => HttpPlaylistRepository(
    ref.watch(authenticatedApiClientProvider),
    ref.watch(keptPlaylistsProvider),
    ref.watch(clockProvider),
    ref.watch(playlistEditsProvider),
  ),
);

/// Synchronisation d'une playlist avec le compte.
final syncPlaylistProvider = Provider<SyncPlaylist>(
  (ref) => SyncPlaylist(ref.watch(playlistRepositoryProvider)),
);

/// Playlist assez récente pour s'ouvrir sans la synchroniser, ou non.
final isPlaylistRecentProvider = Provider<IsPlaylistRecent>(
  (ref) => IsPlaylistRecent(ref.watch(playlistRepositoryProvider)),
);

/// Playlist gardée sur l'appareil, telle qu'à sa dernière synchronisation ;
/// `null` tant qu'aucune n'a abouti ou si elle n'existe plus.
final StreamProviderFamily<PlaylistDetails?, LibraryId> playlistProvider =
    StreamProvider.autoDispose.family<PlaylistDetails?, LibraryId>(
      (ref, id) => WatchPlaylist(ref.watch(playlistRepositoryProvider))(id),
    );

/// Choix de l'image d'une playlist, remplacé dans les tests.
final playlistImagePickerProvider = Provider<PlaylistImagePicker>(
  (ref) => PlaylistImagePicker(ImagePicker()),
);

/// Recadrage en carré de l'image d'une playlist (ADR 0022).
final squareImageCropperProvider = Provider<SquareImageCropper>(
  (ref) => const SquareImageCropper(),
);
