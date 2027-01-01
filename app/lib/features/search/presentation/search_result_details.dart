import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/catalog_links.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';
import 'package:ytmusic_client/core/ui/duration_text.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Ligne de détails d'un résultat : genre, artistes, puis durée, année ou
/// auteur, séparés par le séparateur traduit.
String resultDetails(SearchResult result, AppLocalizations l10n) {
  final parts = switch (result) {
    TrackResult() => [
      if (result.isVideo) l10n.searchKindVideo else l10n.searchKindSong,
      ?_names([for (final artist in result.artists) artist.name]),
      if (result.duration case final duration?) durationText(duration, l10n),
    ],
    AlbumResult() => [
      l10n.searchKindAlbum,
      ?_names(result.artists),
      if (result.year case final year?) '$year',
    ],
    ArtistResult() => [l10n.searchKindArtist],
    PlaylistResult() => [l10n.searchKindPlaylist, ?result.author],
  };
  return parts.join(l10n.searchDetailsSeparator);
}

String? _names(List<String> artists) =>
    artists.isEmpty ? null : artists.join(', ');

/// Détails d'un titre, ses artistes et son album liés à leur page : genre,
/// artistes, album (sauf [showAlbum] faux), durée (sauf [showDuration] faux).
List<List<CreditLink>> trackDetails(
  BuildContext context,
  TrackResult track, {
  bool showAlbum = true,
  bool showDuration = true,
}) {
  final l10n = context.l10n;
  final credits = trackCredits(
    context,
    artists: track.artists,
    album: showAlbum ? track.album : null,
  );
  return [
    [CreditLink(track.isVideo ? l10n.searchKindVideo : l10n.searchKindSong)],
    ...credits,
    if (track.duration case final duration? when showDuration)
      [CreditLink(durationText(duration, l10n))],
  ];
}

/// Libellé d'un filtre.
String filterLabel(SearchFilter filter, AppLocalizations l10n) =>
    switch (filter) {
      SearchFilter.all => l10n.searchFilterAll,
      SearchFilter.songs => l10n.searchFilterSongs,
      SearchFilter.videos => l10n.searchFilterVideos,
      SearchFilter.albums => l10n.searchFilterAlbums,
      SearchFilter.artists => l10n.searchFilterArtists,
      SearchFilter.playlists => l10n.searchFilterPlaylists,
    };
