import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';

final _controlCharacters = RegExp('[\u0000-\u001f\u007f]');

/// Texte recherché (US-SEARCH-01) : même règle que le contrat du serveur.
///
/// Donnée personnelle : jamais dans un journal, d'où un [toString] masqué.
@immutable
final class SearchQuery {
  const new _(this.text);

  /// Longueur maximale, comme `SearchText` dans docs/api/openapi.json.
  static const maxLength = 200;

  /// Valide un texte saisi : espaces en bordure retirés, 1 à [maxLength]
  /// caractères, aucun caractère de contrôle.
  static Result<SearchQuery, SearchFailure> create(String raw) {
    final text = raw.trim();
    final isValid =
        text.isNotEmpty &&
        text.length <= maxLength &&
        !_controlCharacters.hasMatch(text);
    return isValid
        ? Success(SearchQuery._(text))
        : const Err(SearchFailure.invalidQuery);
  }

  /// Texte, sans espaces en bordure.
  final String text;

  /// Même recherche à la casse près : une seule entrée dans l'historique.
  bool sameAs(SearchQuery other) =>
      other.text.toLowerCase() == text.toLowerCase();

  @override
  bool operator ==(Object other) => other is SearchQuery && other.text == text;

  @override
  int get hashCode => text.hashCode;

  @override
  String toString() => 'SearchQuery(***)';
}
