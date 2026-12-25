import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';

/// Genre d'un élément de la bibliothèque.
enum LibraryItemKind {
  track,
  playlist,

  /// Ligne d'une playlist : distingue les copies d'un même titre.
  playlistRow;

  /// Formats du contrat du serveur (docs/api/openapi.json).
  RegExp get _pattern => switch (this) {
    track => RegExp(r'^[A-Za-z0-9_-]{11}$'),
    playlist => RegExp(r'^[A-Za-z0-9_-]{2,64}$'),
    playlistRow => RegExp(r'^[A-Za-z0-9_.=-]{1,200}$'),
  };
}

/// Identifiant d'un titre aimé, d'une playlist ou d'une de ses lignes, validé
/// à la frontière (réponse du serveur ou base locale) : il servira à lire le
/// titre et à ouvrir la playlist.
@immutable
final class LibraryId {
  const new _(this.kind, this.value);

  /// Valide un identifiant d'élément de [kind].
  static Result<LibraryId, LibraryFailure> create(
    LibraryItemKind kind,
    String raw,
  ) => kind._pattern.hasMatch(raw)
      ? Success(LibraryId._(kind, raw))
      : const Err(LibraryFailure.unexpected);

  /// Genre de l'élément identifié.
  final LibraryItemKind kind;

  /// Identifiant brut.
  final String value;

  @override
  bool operator ==(Object other) =>
      other is LibraryId && other.kind == kind && other.value == value;

  @override
  int get hashCode => Object.hash(kind, value);

  @override
  String toString() => 'LibraryId(${kind.name}, $value)';
}
