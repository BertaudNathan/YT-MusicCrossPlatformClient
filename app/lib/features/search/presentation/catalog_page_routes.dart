import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/routing/catalog_links.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/album_page.dart';
import 'package:ytmusic_client/features/search/presentation/artist_page.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_frame.dart';

/// Routes des pages album et artiste, placées par le routeur sous la garde
/// d'authentification.
final List<RouteBase> catalogPageRoutes = [
  GoRoute(
    path: AppRoutes.album,
    builder: (context, state) => _pageOf(
      CatalogKind.album,
      state.pathParameters['albumId'],
      (id) => AlbumPage(id: id),
    ),
  ),
  GoRoute(
    path: AppRoutes.artist,
    builder: (context, state) => _pageOf(
      CatalogKind.artist,
      state.pathParameters['artistId'],
      (id) => ArtistPage(id: id),
    ),
  ),
];

/// Un chemin peut venir d'un lien : son identifiant est revalidé (A03).
Widget _pageOf(
  CatalogKind kind,
  String? raw,
  Widget Function(CatalogId id) page,
) => CatalogId.create(
  kind,
  raw ?? '',
).fold(page, (_) => const MissingCatalogPage());

/// Ouvre la page de [result] s'il en a une (album, artiste).
VoidCallback? openerOf(BuildContext context, SearchResult result) =>
    switch (result) {
      AlbumResult(:final id) => () => openAlbumPage(context, id.value),
      ArtistResult(:final id) => () => openArtistPage(context, id.value),
      _ => null,
    };
