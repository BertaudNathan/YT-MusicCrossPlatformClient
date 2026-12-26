import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/artists_dialog.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

// Liens d'un titre vers les pages de ses artistes et de son album
// (US-LIBRARY-05), partagés par la recherche, les pages et le lecteur.

/// Ouvre la page de l'artiste [id] ; la route le revalide.
void openArtistPage(BuildContext context, String id) =>
    unawaited(context.push(AppRoutes.artistOf(id)));

/// Ouvre la page de l'album [id] ; la route le revalide.
void openAlbumPage(BuildContext context, String id) =>
    unawaited(context.push(AppRoutes.albumOf(id)));

/// Ouvre la page de la playlist [id] ; la route le revalide.
void openPlaylistPage(BuildContext context, String id) =>
    unawaited(context.push(AppRoutes.playlistOf(id)));

/// Crédits d'un titre : ses artistes, puis son album s'il est connu.
List<List<CreditLink>> trackCredits(
  BuildContext context, {
  required List<Credit> artists,
  Credit? album,
}) {
  final links = _pageLinks(context, artists, album).toList();
  return [
    [
      for (final link in links)
        if (!link.album) link.credit,
    ],
    [
      for (final link in links)
        if (link.album) link.credit,
    ],
  ];
}

/// Entrées de menu d'un titre : « Voir l'artiste », ou « Voir les artistes »
/// qui les liste avec leur photo quand plusieurs ont une page, puis
/// « Voir l'album ».
List<MenuAction> trackPageActions(
  BuildContext context, {
  required List<Credit> artists,
  Credit? album,
}) {
  final linked = [
    for (final artist in artists)
      if (artist.pageId != null) artist,
  ];
  return [
    if (linked.length > 1) _artistsAction(context, linked),
    for (final link in _pageLinks(
      context,
      linked.length > 1 ? [] : artists,
      album,
    ))
      if ((link.credit.onOpen, link.credit.openLabel) case (
        final open?,
        final label?,
      ))
        MenuAction(
          label: label,
          icon: link.album ? Icons.album : Icons.person,
          onSelected: open,
        ),
  ];
}

/// « Voir les artistes » : la liste de [linked], avec leur photo.
MenuAction _artistsAction(BuildContext context, List<Credit> linked) =>
    MenuAction(
      label: context.l10n.trackGoToArtists,
      icon: Icons.people,
      onSelected: () => unawaited(
        showArtistsDialog(
          context,
          artists: linked,
          onOpen: (id) => openArtistPage(context, id),
        ),
      ),
    );

typedef _PageLink = ({CreditLink credit, bool album});

Iterable<_PageLink> _pageLinks(
  BuildContext context,
  List<Credit> artists,
  Credit? album,
) sync* {
  final l10n = context.l10n;
  final linked = artists.where((a) => a.pageId != null).length;
  for (final artist in artists) {
    final id = artist.pageId;
    yield (
      album: false,
      credit: CreditLink(
        artist.name,
        onOpen: id == null ? null : () => openArtistPage(context, id),
        openLabel: linked == 1
            ? l10n.trackGoToArtist
            : l10n.trackGoToArtistNamed(artist.name),
      ),
    );
  }
  if (album == null) return;
  final id = album.pageId;
  yield (
    album: true,
    credit: CreditLink(
      album.name,
      onOpen: id == null ? null : () => openAlbumPage(context, id),
      openLabel: l10n.trackGoToAlbum,
    ),
  );
}
