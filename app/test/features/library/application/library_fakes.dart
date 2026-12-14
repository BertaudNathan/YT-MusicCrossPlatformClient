import 'dart:async';

import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_repository.dart';

/// Dépôt factice : `kept` est la bibliothèque gardée ; la synchronisation
/// renvoie `next` (un succès la garde), une fois `gate` complété.
final class FakeLibraryRepository implements LibraryRepository {
  new({this.kept, this.next});

  Library? kept;
  Result<Library, LibraryFailure>? next;

  /// Retient la synchronisation tant qu'il n'est pas complété.
  Completer<void>? gate;
  int syncs = 0;
  final _changes = StreamController<Library?>.broadcast();

  @override
  Stream<Library?> watch() async* {
    yield kept;
    yield* _changes.stream;
  }

  @override
  Future<Result<Library, LibraryFailure>> sync() async {
    syncs++;
    await gate?.future;
    final result = next ?? const Err(LibraryFailure.unexpected);
    if (result case Success(:final value)) {
      kept = value;
      _changes.add(value);
    }
    return result;
  }
}
