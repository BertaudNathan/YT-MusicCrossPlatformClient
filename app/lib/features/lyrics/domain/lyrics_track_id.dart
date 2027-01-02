import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';

/// Identifiant YouTube d'un titre dont on veut les paroles, validé : il sert
/// à construire le chemin de la requête.
@immutable
final class LyricsTrackId {
  const new _(this.value);

  static final _pattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

  /// Valide un identifiant de vidéo YouTube (11 caractères).
  static Result<LyricsTrackId, LyricsFailure> create(String raw) =>
      _pattern.hasMatch(raw)
      ? Success(LyricsTrackId._(raw))
      : const Err(LyricsFailure.unexpected);

  /// Identifiant brut.
  final String value;

  @override
  bool operator ==(Object other) =>
      other is LyricsTrackId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'LyricsTrackId($value)';
}
