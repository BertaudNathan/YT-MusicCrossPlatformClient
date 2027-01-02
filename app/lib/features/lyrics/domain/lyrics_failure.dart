import 'package:ytmusic_client/core/domain/failure.dart';

/// Raisons pour lesquelles les paroles d'un titre ne s'affichent pas,
/// traduites dans la présentation.
final class LyricsFailure extends Failure {
  const new _(super.code);

  /// YouTube Music n'a pas de paroles pour ce titre.
  static const none = LyricsFailure._('lyrics_none');

  /// Serveur injoignable.
  static const offline = LyricsFailure._('lyrics_offline');

  /// Serveur ou YouTube Music indisponibles pour le moment.
  static const unavailable = LyricsFailure._('lyrics_unavailable');

  /// Session refusée : l'app redemande la connexion (US-AUTH-06).
  static const signedOut = LyricsFailure._('lyrics_signed_out');

  /// Réponse inattendue du serveur, ou identifiant invalide.
  static const unexpected = LyricsFailure._('lyrics_unexpected');
}
