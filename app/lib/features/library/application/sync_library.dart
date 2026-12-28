import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_repository.dart';

/// Met la bibliothèque gardée à jour depuis le compte (US-LIBRARY-01).
final class SyncLibrary {
  const new(this._repository);

  final LibraryRepository _repository;

  Future<Result<Library, LibraryFailure>> call() => _repository.sync();
}
