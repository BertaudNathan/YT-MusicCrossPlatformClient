import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/search/domain/kept_catalog_pages.dart';

/// Pages gardées dans la base chiffrée de l'espace du compte (ADR 0006) :
/// retrouvées après une relance de l'app, effacées avec l'espace,
/// invisibles des autres comptes.
final class DriftKeptCatalogPages implements KeptCatalogPages {
  const new(this._db);

  final SpaceDatabase _db;

  $KeptCatalogPageEntriesTable get _table => _db.keptCatalogPageEntries;

  @override
  Future<KeptPage?> find(KeptPageKey key) async {
    final row = await (_db.select(
      _table,
    )..where((row) => _matches(row, key))).getSingleOrNull();
    if (row == null) return null;
    return (body: row.body, fetchedAt: row.fetchedAt.toUtc());
  }

  @override
  Future<void> keep(
    KeptPageKey key,
    KeptPage page, {
    required DateTime openedAt,
    required int limit,
  }) => _db.transaction(() async {
    await _db
        .into(_table)
        .insertOnConflictUpdate(
          KeptCatalogPageEntriesCompanion.insert(
            kind: key.kind.name,
            pageId: key.id,
            languageCode: key.languageCode,
            body: page.body,
            fetchedAt: page.fetchedAt,
            openedAt: openedAt,
          ),
        );
    await _forgetBeyond(limit);
  });

  Future<void> _forgetBeyond(int limit) async {
    final older =
        await (_db.select(_table)
              ..orderBy([(row) => OrderingTerm.desc(row.openedAt)])
              ..limit(-1, offset: limit))
            .get();
    for (final row in older) {
      await (_db.delete(_table)..where(
            (r) =>
                r.kind.equals(row.kind) &
                r.pageId.equals(row.pageId) &
                r.languageCode.equals(row.languageCode),
          ))
          .go();
    }
  }

  static Expression<bool> _matches(
    $KeptCatalogPageEntriesTable row,
    KeptPageKey key,
  ) =>
      row.kind.equals(key.kind.name) &
      row.pageId.equals(key.id) &
      row.languageCode.equals(key.languageCode);
}
