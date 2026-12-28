import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';

/// Identifiant YouTube d'un titre à lire, validé : il sert à demander son
/// flux.
@immutable
final class TrackId {
  const new _(this.value);

  static final _pattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

  /// Valide un identifiant de vidéo YouTube (11 caractères).
  static Result<TrackId, PlaybackFailure> create(String raw) =>
      _pattern.hasMatch(raw)
      ? Success(TrackId._(raw))
      : const Err(PlaybackFailure.invalidTrack);

  /// Identifiant brut.
  final String value;

  @override
  bool operator ==(Object other) => other is TrackId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'TrackId($value)';
}
