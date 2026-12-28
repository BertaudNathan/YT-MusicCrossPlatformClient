import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/saved_items.dart';

/// Éléments enregistrés dans la base chiffrée de l'espace du compte
/// (ADR 0006) : retrouvés après une relance, même sans réseau, effacés avec
/// l'espace, invisibles des autres comptes.
final class DriftSavedItems implements SavedItems {
  const new(this._db);

  /// Genres d'éléments qui s'enregistrent.
  static const Set<LibraryItemKind> _kinds = {
    LibraryItemKind.album,
    LibraryItemKind.artist,
  };

  final SpaceDatabase _db;

  $SavedItemEntriesTable get _table => _db.savedItemEntries;

  @override
  Stream<List<SavedItem>> watch() =>
      (_db.select(_table)..orderBy([(row) => OrderingTerm.desc(row.savedAt)]))
          .watch()
          .map((rows) => [...rows.map(_read).nonNulls]);

  @override
  Future<void> save(SavedItem item) => _db
      .into(_table)
      .insertOnConflictUpdate(
        SavedItemEntriesCompanion.insert(
          kind: item.id.kind.name,
          itemId: item.id.value,
          title: item.title,
          subtitle: Value(item.subtitle),
          artwork: Value(item.artwork?.uri.toString()),
          savedAt: item.savedAt,
        ),
      );

  @override
  Future<void> remove(LibraryId id) =>
      (_db.delete(_table)..where(
            (row) =>
                row.kind.equals(id.kind.name) & row.itemId.equals(id.value),
          ))
          .go();

  /// Ligne relue : un genre ou un identifiant invalide l'écarte.
  static SavedItem? _read(SavedItemRow row) {
    final kind = LibraryItemKind.values.asNameMap()[row.kind];
    if (kind == null || !_kinds.contains(kind)) return null;
    return LibraryId.create(kind, row.itemId).fold(
      (id) => SavedItem(
        id: id,
        title: row.title,
        subtitle: row.subtitle,
        artwork: switch (row.artwork) {
          final raw? => ArtworkUrl.parse(raw),
          null => null,
        },
        savedAt: row.savedAt.toUtc(),
      ),
      (_) => null,
    );
  }
}
