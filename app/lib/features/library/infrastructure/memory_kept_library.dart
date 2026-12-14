import 'dart:async';

import 'package:ytmusic_client/features/library/domain/kept_library.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';

/// Bibliothèque gardée le temps de la session, quand l'appareil n'a pas
/// d'espace local chiffré (web, ADR 0006) : rien n'est écrit.
final class MemoryKeptLibrary implements KeptLibrary {
  final _changes = StreamController<Library?>.broadcast();
  Library? _library;

  @override
  Stream<Library?> watch() {
    // L'état courant est donné dès l'abonnement, sans manquer de changement.
    StreamSubscription<Library?>? changes;
    late final StreamController<Library?> watcher;
    watcher = StreamController(
      onListen: () {
        watcher.add(_library);
        changes = _changes.stream.listen(watcher.add);
      },
      onCancel: () => changes?.cancel(),
    );
    return watcher.stream;
  }

  @override
  Future<void> keep(Library library) async {
    _library = library;
    _changes.add(library);
  }
}
