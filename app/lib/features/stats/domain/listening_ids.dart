import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';

/// Raison pour laquelle une écoute ne peut pas être enregistrée.
final class ListeningFailure extends Failure {
  const new _(super.code);

  /// Identifiant d'écoute qui n'est pas un UUID version 4.
  static const invalidEvent = ListeningFailure._('listening_invalid_event');

  /// Identifiant de titre mal formé.
  static const invalidTrack = ListeningFailure._('listening_invalid_track');
}

/// Identifiant d'une écoute : UUID version 4, aléatoire, qui ne dit rien de
/// l'appareil, du compte ni de l'heure (stats.md).
@immutable
final class ListeningEventId {
  const new _(this.value);

  static final _pattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  /// Valide un UUID version 4 en minuscules.
  static Result<ListeningEventId, ListeningFailure> create(String raw) =>
      _pattern.hasMatch(raw)
      ? Success(ListeningEventId._(raw))
      : const Err(ListeningFailure.invalidEvent);

  /// Identifiant brut.
  final String value;

  @override
  bool operator ==(Object other) =>
      other is ListeningEventId && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// Identifiant YouTube d'un titre écouté, validé.
@immutable
final class ListenedTrackId {
  const new _(this.value);

  static final _pattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

  /// Valide un identifiant de vidéo YouTube (11 caractères).
  static Result<ListenedTrackId, ListeningFailure> create(String raw) =>
      _pattern.hasMatch(raw)
      ? Success(ListenedTrackId._(raw))
      : const Err(ListeningFailure.invalidTrack);

  /// Identifiant brut.
  final String value;

  @override
  bool operator ==(Object other) =>
      other is ListenedTrackId && other.value == value;

  @override
  int get hashCode => value.hashCode;
}
