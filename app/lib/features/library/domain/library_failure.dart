import 'package:ytmusic_client/core/domain/failure.dart';

/// Raisons pour lesquelles la bibliothèque ou une playlist n'a pas pu être
/// synchronisée, traduites dans la présentation. Ce qui est gardé reste
/// lisible.
final class LibraryFailure extends Failure {
  const new _(super.code);

  /// Serveur injoignable : la synchronisation attendra le réseau
  /// (offline.md).
  static const offline = LibraryFailure._('library_offline');

  /// Serveur ou YouTube indisponibles pour le moment (quota compris).
  static const unavailable = LibraryFailure._('library_unavailable');

  /// Session refusée : l'app redemande la connexion (US-AUTH-06).
  static const signedOut = LibraryFailure._('library_signed_out');

  /// La playlist demandée n'existe plus, ou le compte ne peut plus la voir.
  static const notFound = LibraryFailure._('library_not_found');

  /// Réponse inattendue du serveur, ou élément invalide.
  static const unexpected = LibraryFailure._('library_unexpected');
}
