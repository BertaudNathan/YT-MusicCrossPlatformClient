import 'package:meta/meta.dart';

/// Artiste ou album crédité sur un titre, avec l'identifiant de sa page dans
/// le catalogue quand il en a une.
///
/// [pageId] a été validé par la frontière qui l'a reçu ; la route qui ouvre
/// la page le revalide, car il peut aussi venir du stockage local.
@immutable
final class Credit {
  const new(this.name, {this.pageId});

  /// Nom affiché, tel que fourni par YouTube Music.
  final String name;

  /// `null` : pas de page à ouvrir.
  final String? pageId;

  @override
  bool operator ==(Object other) =>
      other is Credit && other.name == name && other.pageId == pageId;

  @override
  int get hashCode => Object.hash(name, pageId);

  @override
  String toString() => 'Credit($name, $pageId)';
}
