import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/library/application/save_to_library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/saved_items.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_saved_items.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_saved_items.dart';

/// Albums et artistes enregistrés : dans la base chiffrée de l'espace du
/// compte, ou en mémoire le temps de la session sans espace (web).
final savedItemsStoreProvider = Provider<SavedItems>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? MemorySavedItems() : DriftSavedItems(db);
});

/// Vrai quand un enregistrement ira dans l'espace du compte : pendant son
/// ouverture (lancement, changement de compte), le stockage est provisoire,
/// en mémoire, et serait perdu une fois l'espace ouvert.
final savedItemsWritableProvider = Provider<bool>(
  (ref) => !ref.watch(openSpaceProvider).isLoading,
);

/// Albums et artistes enregistrés, du dernier au premier.
final StreamProvider<List<SavedItem>> savedItemsProvider =
    StreamProvider.autoDispose<List<SavedItem>>(
      (ref) => WatchSavedItems(ref.watch(savedItemsStoreProvider))(),
    );

/// Identifiants des éléments enregistrés.
final Provider<Set<LibraryId>> savedIdsProvider =
    Provider.autoDispose<Set<LibraryId>>(
      (ref) => {
        for (final item
            in ref.watch(savedItemsProvider).value ?? const <SavedItem>[])
          item.id,
      },
    );

/// Ce qu'il faut garder d'un album ou d'un artiste pour l'afficher dans la
/// bibliothèque.
typedef SavedItemDraft = ({
  LibraryId id,
  String title,
  String? subtitle,
  ArtworkUrl? artwork,
});

/// Enregistre [item] dans la bibliothèque, ou l'en retire s'il y était.
void toggleSaved(WidgetRef ref, SavedItemDraft item, {required bool saved}) {
  final store = ref.read(savedItemsStoreProvider);
  unawaited(
    saved
        ? RemoveFromLibrary(store)(item.id)
        : SaveToLibrary(store, ref.read(clockProvider))(
            id: item.id,
            title: item.title,
            subtitle: item.subtitle,
            artwork: item.artwork,
          ),
  );
}
