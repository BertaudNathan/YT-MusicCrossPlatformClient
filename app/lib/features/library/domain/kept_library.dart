import 'package:ytmusic_client/features/library/domain/library.dart';

/// Bibliothèque gardée sur l'appareil, dans l'espace du compte (ADR 0006) :
/// lisible sans réseau (US-OFFLINE-01).
abstract interface class KeptLibrary {
  /// Bibliothèque gardée dès l'abonnement, puis à chaque changement ; `null`
  /// si aucune n'a encore été gardée.
  Stream<Library?> watch();

  /// Remplace la bibliothèque gardée par [library], en une fois.
  Future<void> keep(Library library);
}
