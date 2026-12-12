import 'package:ytmusic_client/core/domain/failure.dart';

/// Raisons pour lesquelles une recherche n'aboutit pas, traduites dans la
/// présentation.
final class SearchFailure extends Failure {
  const new _(super.code);

  /// Texte vide, trop long ou contenant des caractères de contrôle.
  static const invalidQuery = SearchFailure._('search_invalid_query');

  /// Serveur injoignable : la recherche dans le catalogue exige le réseau
  /// (offline.md).
  static const offline = SearchFailure._('search_offline');

  /// Serveur ou YouTube Music indisponibles pour le moment.
  static const unavailable = SearchFailure._('search_unavailable');

  /// Session refusée : l'app redemande la connexion (US-AUTH-06).
  static const signedOut = SearchFailure._('search_signed_out');

  /// Album ou artiste inconnu de YouTube Music.
  static const notFound = SearchFailure._('search_not_found');

  /// Réponse inattendue du serveur ; résultat ou identifiant invalide.
  static const unexpected = SearchFailure._('search_unexpected');
}
