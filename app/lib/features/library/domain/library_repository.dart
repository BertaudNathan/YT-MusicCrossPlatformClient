import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';

/// Bibliothèque du compte, gardée dans son espace local (offline.md) :
/// l'interface la lit toujours sur l'appareil ; le réseau ne fait que la
/// synchroniser. Implémentée dans l'infrastructure.
abstract interface class LibraryRepository {
  /// Bibliothèque gardée, puis chacune de ses nouvelles versions ; `null`
  /// tant qu'aucune synchronisation n'a abouti sur cet appareil.
  Stream<Library?> watch();

  /// Demande la bibliothèque au serveur et remplace celle gardée. En cas
  /// d'échec, celle gardée reste inchangée.
  Future<Result<Library, LibraryFailure>> sync();
}
