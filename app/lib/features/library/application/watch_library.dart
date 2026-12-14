import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_repository.dart';

/// Suit la bibliothèque gardée sur l'appareil (US-OFFLINE-01).
final class WatchLibrary {
  const new(this._repository);

  final LibraryRepository _repository;

  Stream<Library?> call() => _repository.watch();
}
