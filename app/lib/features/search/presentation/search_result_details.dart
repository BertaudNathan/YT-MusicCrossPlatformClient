import 'package:intl/intl.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Ligne de détails d'un résultat : genre, artistes, puis durée, année ou
/// auteur, séparés par le séparateur traduit.
String resultDetails(SearchResult result, AppLocalizations l10n) {
  final parts = switch (result) {
    TrackResult() => [
      if (result.isVideo) l10n.searchKindVideo else l10n.searchKindSong,
      ?_names(result.artists),
      if (result.duration case final duration?) trackDuration(duration, l10n),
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

/// Durée d'un titre, « 5:38 », chiffres formatés selon la langue.
String trackDuration(Duration duration, AppLocalizations l10n) {
  final minutes = NumberFormat('0', l10n.localeName);
  final seconds = NumberFormat('00', l10n.localeName);
  return l10n.searchTrackDuration(
    minutes.format(duration.inMinutes),
    seconds.format(duration.inSeconds.remainder(60)),
  );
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
