import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/presentation/saved_items_providers.dart';

/// « Enregistrer dans la bibliothèque » d'un album ou d'un artiste
/// (US-LIBRARY-03), puis « Retirer de la bibliothèque » une fois enregistré :
/// tout de suite, même hors-ligne. Masqué si l'identifiant est invalide.
class SaveToLibraryButton extends ConsumerWidget {
  /// Album d'identifiant [id], de [artists].
  new album({
    required String id,
    required String title,
    String? artists,
    ArtworkUrl? artwork,
    super.key,
  }) : _item = _draft(
         LibraryItemKind.album,
         id,
         title: title,
         subtitle: artists,
         artwork: artwork,
       );

  /// Artiste d'identifiant [id].
  new artist({
    required String id,
    required String name,
    ArtworkUrl? photo,
    super.key,
  }) : _item = _draft(LibraryItemKind.artist, id, title: name, artwork: photo);

  final SavedItemDraft? _item;

  static SavedItemDraft? _draft(
    LibraryItemKind kind,
    String id, {
    required String title,
    String? subtitle,
    ArtworkUrl? artwork,
  }) => LibraryId.create(kind, id).fold(
    (id) => (id: id, title: title, subtitle: subtitle, artwork: artwork),
    (_) => null,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = _item;
    if (item == null) return const SizedBox.shrink();
    final saved = ref.watch(savedIdsProvider).contains(item.id);
    // Désactivé tant que l'espace s'ouvre, et que l'on ne sait pas encore
    // si l'élément est enregistré.
    final ready =
        ref.watch(savedItemsWritableProvider) &&
        ref.watch(savedItemsProvider).hasValue;
    // Le libellé dit ce que fait le bouton : enregistrer, ou retirer.
    return AdaptiveActionButton(
      icon: saved ? Icons.library_add_check : Icons.library_add_outlined,
      label: saved
          ? context.l10n.libraryRemoveSaved
          : context.l10n.librarySaveButton,
      onPressed: ready ? () => toggleSaved(ref, item, saved: saved) : null,
    );
  }
}
