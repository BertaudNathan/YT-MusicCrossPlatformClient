import 'package:ytmusic_client/core/domain/audio_quality.dart';

/// Adresse de l'audio du titre [videoId] sur le serveur d'adresse
/// [baseUrl] : `GET /v1/streams/{videoId}` (ADR 0011). [mp4Only] : AAC
/// seulement, pour les lecteurs qui ne lisent pas l'Opus. Ne contient aucun
/// jeton.
Uri streamAddress(
  String baseUrl,
  String videoId, {
  required bool mp4Only,
  required AudioQuality quality,
}) {
  final base = Uri.parse(baseUrl);
  // Chemin de l'adresse du serveur, sans `/` final (`https://hote/api/`).
  final path = base.path.endsWith('/')
      ? base.path.substring(0, base.path.length - 1)
      : base.path;
  final query = {
    if (mp4Only) 'container': 'mp4',
    // `high` est la valeur par défaut du serveur : adresse inchangée.
    if (quality != AudioQuality.high) 'quality': quality.name,
  };
  return base.replace(
    path: '$path/v1/streams/$videoId',
    queryParameters: query.isEmpty ? null : query,
  );
}
