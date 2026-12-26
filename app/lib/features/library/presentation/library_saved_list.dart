import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/catalog_links.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/saved_items.dart';
import 'package:ytmusic_client/features/library/presentation/library_arrangement_providers.dart';
import 'package:ytmusic_client/features/library/presentation/library_toolbar.dart';
import 'package:ytmusic_client/features/library/presentation/saved_items_providers.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_frame.dart';

/// Albums ou artistes enregistrés sur l'appareil (US-LIBRARY-03), du
/// dernier au premier ou dans l'ordre choisi (US-LIBRARY-04) ; toucher
/// l'un ouvre sa page.
class LibrarySavedList extends ConsumerWidget {
  const new({required this.kind, super.key});

  /// [LibraryItemKind.album] ou [LibraryItemKind.artist].
  final LibraryItemKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = [
      for (final item
          in ref.watch(savedItemsProvider).value ?? const <SavedItem>[])
        if (item.id.kind == kind) item,
    ];
    final artist = kind == LibraryItemKind.artist;
    final arrangement = ref.watch(
      libraryArrangementProvider(
        artist ? LibraryTab.artists : LibraryTab.albums,
      ),
    );
    final shown = arrangement.apply(
      items,
      title: (item) => item.title,
      creator: (item) => item.subtitle,
    );
    if (items.isNotEmpty && shown.isEmpty) {
      return LibraryNoMatch(arrangement: arrangement);
    }
    if (items.isEmpty) return _NothingSaved(artist: artist);
    return readableWidth(
      ListView.builder(
        itemCount: shown.length,
        itemBuilder: (context, index) => _SavedTile(item: shown[index]),
      ),
    );
  }
}

/// Aucun album, ou aucun artiste, enregistré.
class _NothingSaved extends StatelessWidget {
  const new({required this.artist});

  final bool artist;

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: artist ? Icons.person : Icons.album,
    message: artist
        ? context.l10n.libraryNoArtists
        : context.l10n.libraryNoAlbums,
  );
}

/// Un album ou un artiste, lu d'un seul tenant par les lecteurs d'écran ;
/// son menu le retire de la bibliothèque.
class _SavedTile extends ConsumerWidget {
  const new({required this.item});

  final SavedItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artist = item.id.kind == LibraryItemKind.artist;
    final l10n = context.l10n;
    return MergeSemantics(
      child: ListTile(
        onTap: () => artist
            ? openArtistPage(context, item.id.value)
            : openAlbumPage(context, item.id.value),
        leading: ArtworkImage(
          uri: item.artwork?.uri,
          placeholder: artist ? Icons.person : Icons.album,
          round: artist,
        ),
        title: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: switch (item.subtitle) {
          final subtitle? => Text(subtitle, maxLines: 1),
          null => null,
        },
        trailing: ActionsMenuButton(
          label: l10n.queueTrackActions(item.title),
          actions: [
            MenuAction(
              label: l10n.libraryRemoveSaved,
              icon: Icons.library_add_check,
              onSelected: () => toggleSaved(ref, item.draft, saved: true),
            ),
          ],
        ),
      ),
    );
  }
}

extension on SavedItem {
  SavedItemDraft get draft =>
      (id: id, title: title, subtitle: subtitle, artwork: artwork);
}
