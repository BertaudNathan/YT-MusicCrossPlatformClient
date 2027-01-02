import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';

/// Titre à lire après celui en cours, selon ce qui est à portée : hors
/// connexion, seulement les titres gardés sur l'appareil.
extension PlayableTracks on StreamResolver {
  /// Titre suivant lisible ; s'il n'y en a aucun, le suivant tout court, dont
  /// l'échec dira pourquoi rien ne se lit.
  PlaybackQueue? nextIn(PlaybackQueue? queue) =>
      queue?.nextWhere(canPlay) ?? queue?.next();

  /// Comme [nextIn], vers l'arrière.
  PlaybackQueue? previousIn(PlaybackQueue? queue) =>
      queue?.previousWhere(canPlay) ?? queue?.previous();

  /// Titre qui remplace celui en cours, illisible à cause de [failure]. Sans
  /// lecture sur la plateforme, les suivants échoueraient aussi ; hors
  /// connexion ou si YouTube bloque, sauf ceux de l'appareil. Après le
  /// dernier, on ne recommence pas : tous pourraient échouer.
  PlaybackQueue? replacementIn(PlaybackQueue queue, PlaybackFailure failure) =>
      switch (failure) {
        PlaybackFailure.unsupported => null,
        PlaybackFailure.offline ||
        PlaybackFailure.blocked => queue.nextWhere(isKept, wrap: false),
        _ => queue.nextWhere(canPlay, wrap: false),
      };
}
