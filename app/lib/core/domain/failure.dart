/// Échec métier ou technique, sans texte affiché : le [code] est traduit dans
/// la couche présentation (voir docs/conventions/i18n.md).
abstract base class Failure {
  /// Crée un échec identifié par [code].
  const new(this.code);

  /// Code stable, en `snake_case`, utilisé pour la traduction et les tests.
  final String code;
}
