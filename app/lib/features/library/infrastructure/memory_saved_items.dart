import 'dart:async';

import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/saved_items.dart';

/// Éléments enregistrés le temps de la session, quand l'appareil n'a pas
/// d'espace local chiffré (web, ADR 0006) : rien n'est écrit.
final class MemorySavedItems implements SavedItems {
  final _changes = StreamController<List<SavedItem>>.broadcast();
  final _items = <LibraryId, SavedItem>{};

  List<SavedItem> get _latestFirst =>
      _items.values.toList()..sort((a, b) => b.savedAt.compareTo(a.savedAt));

  @override
  Stream<List<SavedItem>> watch() {
    // L'état courant est donné dès l'abonnement, sans manquer de changement.
    StreamSubscription<List<SavedItem>>? changes;
    late final StreamController<List<SavedItem>> watcher;
    watcher = StreamController(
      onListen: () {
        watcher.add(_latestFirst);
        changes = _changes.stream.listen(watcher.add);
      },
      onCancel: () => changes?.cancel(),
    );
    return watcher.stream;
  }

  @override
  Future<void> save(SavedItem item) async {
    _items[item.id] = item;
    _changes.add(_latestFirst);
  }

  @override
  Future<void> remove(LibraryId id) async {
    if (_items.remove(id) != null) _changes.add(_latestFirst);
  }
}
