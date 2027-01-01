import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/routing/catalog_links.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/page_actions.dart';
import 'package:ytmusic_client/core/ui/components/split_page.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_all_button.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_track_of.dart';
import 'package:ytmusic_client/features/library/presentation/save_to_library_button.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/catalog_pages.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_frame.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_header.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_providers.dart';
import 'package:ytmusic_client/features/search/presentation/track_actions.dart';

/// Page d'un album (US-LIBRARY-05) : ses titres se lisent dans l'ordre, ses
/// artistes ouvrent leur page.
class AlbumPage extends ConsumerWidget {
  const new({required this.id, super.key});

  final CatalogId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (
      id: id,
      languageCode: Localizations.localeOf(context).languageCode,
    );
    return CatalogPageFrame<AlbumDetails>(
      page: ref.watch(albumDetailsProvider(key)),
      titleOf: (album) => album.title,
      onRetry: () => ref.invalidate(albumDetailsProvider(key)),
      builder: (context, album) => _AlbumView(album: album),
    );
  }
}

class _AlbumView extends ConsumerWidget {
  const new({required this.album});

  final AlbumDetails album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracks = [for (final entry in album.tracks) entry.track];
    final actions = trackActionsOn(context, ref, tracks);
    return SplitPage(
      header: Column(
        children: [
          _AlbumHeader(album: album),
          _AlbumActions(
            album: album,
            onPlay: tracks.isEmpty ? null : () => actions.play(tracks.first),
          ),
        ],
      ),
      list: (header) => ListView(
        children: [
          ?header,
          for (final entry in album.tracks)
            trackTileOf(
              context,
              actions,
              entry.track,
              leading: _TrackNumber(entry.number),
              showAlbum: false,
            ),
        ],
      ),
    );
  }
}

/// « Lire » l'album depuis le début, « Enregistrer dans la bibliothèque »
/// (US-LIBRARY-03) et « Télécharger » (US-OFFLINE-02).
class _AlbumActions extends StatelessWidget {
  const new({required this.album, required this.onPlay});

  final AlbumDetails album;

  /// `null` : l'album n'a aucun titre lisible.
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: AppSizes.spaceSm),
    child: PageActions(
      primary: onPlay == null
          ? null
          : AdaptiveActionButton(
              icon: Icons.play_arrow,
              label: context.l10n.albumPlayButton,
              onPressed: onPlay,
              variant: AppButtonVariant.primary,
            ),
      actions: [
        SaveToLibraryButton.album(
          id: album.id.value,
          title: album.title,
          artists: [for (final artist in album.artists) artist.name].join(', '),
          artwork: album.artwork,
        ),
        DownloadAllButton(
          title: album.title,
          tracks: [
            for (final entry in album.tracks) ?downloadTrackOf(entry.track),
          ],
        ),
      ],
    ),
  );
}

class _AlbumHeader extends StatelessWidget {
  const new({required this.album});

  final AlbumDetails album;

  @override
  Widget build(BuildContext context) => CatalogPageHeader(
    title: album.title,
    artwork: album.artwork?.uri,
    placeholder: Icons.album,
    details: [
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (final artist in album.artists) _ArtistLink(artist: artist),
        ],
      ),
      if (album.year case final year?) Text('$year'),
    ],
  );
}

/// Artiste de l'album : un lien vers sa page quand il en a une.
class _ArtistLink extends StatelessWidget {
  const new({required this.artist});

  final Credit artist;

  @override
  Widget build(BuildContext context) {
    final id = artist.pageId;
    if (id == null) return Text(artist.name);
    return TextButton(
      onPressed: () => openArtistPage(context, id),
      child: Text(
        artist.name,
        semanticsLabel: context.l10n.albumOpenArtist(artist.name),
      ),
    );
  }
}

/// Numéro du titre dans l'album, à la place de la pochette répétée.
class _TrackNumber extends StatelessWidget {
  const new(this.number);

  final int? number;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: AppSizes.artworkSm,
    child: Text(
      number == null ? '' : '$number',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleMedium,
    ),
  );
}
