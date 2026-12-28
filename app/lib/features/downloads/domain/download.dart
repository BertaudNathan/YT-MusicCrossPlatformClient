import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';

/// Titre à télécharger, avec tout ce qu'il faut pour l'afficher sans réseau.
@immutable
final class DownloadTrack {
  const new({
    required this.id,
    required this.title,
    required this.artists,
    this.album,
    this.duration,
    this.artwork,
  });

  final DownloadId id;
  final String title;
  final List<Credit> artists;
  final Credit? album;
  final Duration? duration;
  final ArtworkUrl? artwork;

  /// Images à garder avec le titre : sa pochette et les photos de ses
  /// artistes.
  Set<Uri> get images => {
    ?artwork?.uri,
    for (final artist in artists) ?artist.artwork?.uri,
  };
}

/// Où en est un téléchargement.
enum DownloadStatus {
  /// Demandé : en cours, en file, ou en attente du réseau.
  waiting,

  /// Gardé sur l'appareil, lisible sans réseau.
  done,

  /// Abandonné : le titre n'est plus disponible, ou sans espace ; peut être
  /// redemandé.
  failed,

  /// Refusé : la limite de stockage est atteinte (US-OFFLINE-04) ; peut être
  /// redemandé.
  noRoom,
}

/// Téléchargement d'un titre (glossaire : Download).
@immutable
final class Download {
  const new({
    required this.track,
    required this.status,
    required this.requestedAt,
    this.playedAt,
  });

  final DownloadTrack track;
  final DownloadStatus status;

  /// Heure de la demande : l'ordre de la liste des téléchargements.
  final DateTime requestedAt;

  /// Dernière lecture depuis l'appareil, ou `null`.
  final DateTime? playedAt;

  DownloadId get id => track.id;

  /// Dernier usage : la lecture, ou à défaut la demande.
  DateTime get lastUsedAt {
    final played = playedAt;
    return played != null && played.isAfter(requestedAt) ? played : requestedAt;
  }

  /// Le même, dans l'état [status].
  Download withStatus(DownloadStatus status) => Download(
    track: track,
    status: status,
    requestedAt: requestedAt,
    playedAt: playedAt,
  );

  /// Le même, lu à [at].
  Download playedOn(DateTime at) => Download(
    track: track,
    status: status,
    requestedAt: requestedAt,
    playedAt: at,
  );
}
