import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// Plateforme sans lecture (web, ADR 0011) : chaque titre est refusé avec un
/// message clair.
final class UnsupportedStreamResolver implements StreamResolver {
  const new();

  @override
  Future<Result<StreamSource, PlaybackFailure>> resolve(TrackId track) async =>
      const Err(PlaybackFailure.unsupported);

  @override
  bool isKept(TrackId track) => false;

  // L'échec, lui, dira pourquoi.
  @override
  bool canPlay(TrackId track) => true;

  @override
  void keepReady(List<TrackId> tracks) {}
}
