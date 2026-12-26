import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';

/// Artiste ou album crédité sur un titre, avec l'identifiant de sa page dans
/// le catalogue quand il en a une.
///
/// [pageId] a été validé par la frontière qui l'a reçu ; la route qui ouvre
/// la page le revalide, car il peut aussi venir du stockage local.
@immutable
final class Credit {
  const new(this.name, {this.pageId, this.artwork});

  /// Nom affiché, tel que fourni par YouTube Music.
  final String name;

  /// `null` : pas de page à ouvrir.
  final String? pageId;

  /// Photo d'un artiste, gardée avec le titre pour l'afficher hors-ligne
  /// (ADR 0027) ; `null` si elle n'est pas connue.
  final ArtworkUrl? artwork;

  @override
  bool operator ==(Object other) =>
      other is Credit &&
      other.name == name &&
      other.pageId == pageId &&
      other.artwork?.uri == artwork?.uri;

  @override
  int get hashCode => Object.hash(name, pageId, artwork?.uri);

  @override
  String toString() => 'Credit($name, $pageId, ${artwork?.uri})';
}
