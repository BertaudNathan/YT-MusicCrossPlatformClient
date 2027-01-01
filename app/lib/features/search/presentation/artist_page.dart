import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/expandable_section.dart';
import 'package:ytmusic_client/core/ui/components/foldable_text.dart';
import 'package:ytmusic_client/core/ui/components/page_actions.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/components/split_page.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/library/presentation/save_to_library_button.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/catalog_pages.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_frame.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_header.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_providers.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_routes.dart';
import 'package:ytmusic_client/features/search/presentation/search_result_tile.dart';
import 'package:ytmusic_client/features/search/presentation/start_radio.dart';
import 'package:ytmusic_client/features/search/presentation/track_actions.dart';

/// Page d'un artiste (US-LIBRARY-05) : nom et photo, titres populaires,
/// albums, singles et EP (4 premiers, puis « Tout afficher »), et enfin sa
/// présentation. Chaque section est titrée pour les lecteurs d'écran.
class ArtistPage extends ConsumerWidget {
  const new({required this.id, super.key});

  final CatalogId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (
      id: id,
      languageCode: Localizations.localeOf(context).languageCode,
    );
    return CatalogPageFrame<ArtistDetails>(
      page: ref.watch(artistDetailsProvider(key)),
      titleOf: (artist) => artist.name,
      onRetry: () => ref.invalidate(artistDetailsProvider(key)),
      builder: (context, artist) => _ArtistView(artist: artist),
    );
  }
}

class _ArtistView extends ConsumerWidget {
  const new({required this.artist});

  final ArtistDetails artist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final actions = trackActionsOn(context, ref, artist.topTracks);
    return SplitPage(
      header: _ArtistHeader(artist: artist),
      list: (header) => ListView(
        children: [
          ?header,
          ExpandableSection(
            title: l10n.artistTopTracksTitle,
            children: [
              for (final track in artist.topTracks)
                trackTileOf(context, actions, track),
            ],
          ),
          _albums(context, l10n.artistAlbumsTitle, artist.albums),
          _albums(context, l10n.artistSinglesTitle, artist.singles),
          if (artist.description case final text?) _About(text: text),
        ],
      ),
    );
  }

  static Widget _albums(
    BuildContext context,
    String title,
    List<AlbumResult> albums,
  ) => ExpandableSection(
    title: title,
    children: [
      for (final album in albums)
        SearchResultTile(result: album, onTap: openerOf(context, album)),
    ],
  );
}

/// Photo ronde et, à côté, le nom annoncé comme titre de la page, puis
/// « Lancer la radio » et « Enregistrer dans la bibliothèque ». En colonne sur
/// un écran large, la photo au-dessus.
class _ArtistHeader extends StatelessWidget {
  const new({required this.artist});

  final ArtistDetails artist;

  @override
  Widget build(BuildContext context) => SplitPage.isSplit(context)
      ? CatalogPageHeader(
          title: artist.name,
          artwork: artist.artwork?.uri,
          placeholder: Icons.person,
          round: true,
          details: [_ArtistActions(artist: artist)],
        )
      : _besidePhoto(context);

  Widget _besidePhoto(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
    child: Row(
      spacing: AppSizes.spaceMd,
      children: [
        ArtworkImage(
          uri: artist.artwork?.uri,
          placeholder: Icons.person,
          size: AppSizes.artworkProfile,
          round: true,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSizes.spaceSm,
            children: [
              AppHeading(
                child: Text(
                  artist.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              _ArtistActions(artist: artist),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ArtistActions extends StatelessWidget {
  const new({required this.artist});

  final ArtistDetails artist;

  @override
  Widget build(BuildContext context) => PageActions(
    alignment: WrapAlignment.start,
    actions: [
      StartRadioButton(seed: artist.id, name: artist.name),
      SaveToLibraryButton.artist(
        id: artist.id.value,
        name: artist.name,
        photo: artist.artwork,
      ),
    ],
  );
}

/// Présentation de l'artiste : 4 lignes, puis « Lire la suite » ; ses
/// adresses web s'ouvrent dans le navigateur du système.
class _About extends ConsumerWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = ref.read(urlOpenerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(context.l10n.artistAboutTitle),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSizes.spaceMd,
          ),
          child: FoldableText(text, onOpenLink: (uri) => unawaited(open(uri))),
        ),
      ],
    );
  }
}
