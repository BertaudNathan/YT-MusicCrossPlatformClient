import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';

/// Genre d'un élément de la bibliothèque.
enum LibraryItemKind {
  track,
  playlist,
  album,
  artist,

  /// Ligne d'une playlist : distingue les copies d'un même titre.
  playlistRow;

  /// Formats du contrat du serveur (docs/api/openapi.json).
  RegExp get _pattern => switch (this) {
    track => RegExp(r'^[A-Za-z0-9_-]{11}$'),
    playlist => RegExp(r'^[A-Za-z0-9_-]{2,64}$'),
    playlistRow => RegExp(r'^[A-Za-z0-9_.=-]{1,200}$'),
    album => RegExp(r'^MPREb_[A-Za-z0-9_-]{1,64}$'),
    artist => RegExp(r'^UC[A-Za-z0-9_-]{22}$'),
  };
}

/// Identifiant d'un élément de la bibliothèque (titre aimé, playlist ou une de
/// ses lignes, album ou artiste enregistré), validé à la frontière (réponse
/// du serveur ou base locale) : il servira à lire le titre ou à ouvrir la
/// page.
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

  /// Playlist automatique des titres aimés, telle que la nomme YouTube Music.
  static const likedPlaylist = LibraryId._(LibraryItemKind.playlist, 'LM');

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
