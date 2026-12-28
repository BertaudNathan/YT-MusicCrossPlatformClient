import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';

/// Genre d'un élément du catalogue YouTube Music.
enum CatalogKind {
  track,
  album,
  artist,
  playlist;

  /// Formats du contrat du serveur (docs/api/openapi.json).
  RegExp get _pattern => switch (this) {
    track => RegExp(r'^[A-Za-z0-9_-]{11}$'),
    album => RegExp(r'^MPREb_[A-Za-z0-9_-]{1,64}$'),
    artist => RegExp(r'^UC[A-Za-z0-9_-]{22}$'),
    playlist => RegExp(r'^[A-Za-z0-9_-]{2,64}$'),
  };
}

/// Identifiant d'un titre, album, artiste ou playlist du catalogue, validé à
/// la frontière : il servira à construire des chemins (lecture, pages).
@immutable
final class CatalogId {
  const new _(this.kind, this.value);

  /// Valide un identifiant reçu du serveur pour un élément de [kind].
  static Result<CatalogId, SearchFailure> create(
    CatalogKind kind,
    String raw,
  ) => kind._pattern.hasMatch(raw)
      ? Success(CatalogId._(kind, raw))
      : const Err(SearchFailure.unexpected);

  /// Genre de l'élément identifié.
  final CatalogKind kind;

  /// Identifiant brut.
  final String value;

  @override
  bool operator ==(Object other) =>
      other is CatalogId && other.kind == kind && other.value == value;

  @override
  int get hashCode => Object.hash(kind, value);

  @override
  String toString() => 'CatalogId(${kind.name}, $value)';
}
