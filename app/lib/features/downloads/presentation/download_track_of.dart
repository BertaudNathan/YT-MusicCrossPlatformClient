import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

// Passage entre un titre du catalogue et un titre téléchargé, qui garde tout
// ce qu'il affiche ; `null` si l'identifiant est invalide.

/// Titre à télécharger tiré d'un résultat du catalogue.
DownloadTrack? downloadTrackOf(TrackResult result) =>
    DownloadId.create(result.id.value).fold(
      (id) => DownloadTrack(
        id: id,
        title: result.title,
        artists: result.artists,
        album: result.album,
        duration: result.duration,
        artwork: result.artwork,
      ),
      (_) => null,
    );

/// Titre téléchargé, lisible comme un résultat du catalogue.
TrackResult? resultOfDownload(DownloadTrack track) =>
    CatalogId.create(CatalogKind.track, track.id.value).fold(
      (id) => TrackResult(
        id: id,
        title: track.title,
        isVideo: false,
        artists: track.artists,
        album: track.album,
        duration: track.duration,
        artwork: track.artwork,
      ),
      (_) => null,
    );
