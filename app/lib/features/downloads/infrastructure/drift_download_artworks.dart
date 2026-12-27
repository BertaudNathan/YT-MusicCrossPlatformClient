import 'dart:typed_data';

import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/downloads/domain/download_store.dart';

/// Images des titres téléchargés dans la base chiffrée de l'espace
/// (ADR 0006).
final class DriftDownloadArtworks implements DownloadArtworks {
  const new(this._db);

  final SpaceDatabase _db;

  $DownloadArtworkEntriesTable get _table => _db.downloadArtworkEntries;

  // Les adresses seulement : les images ne sont lues qu'une par une.
  @override
  Stream<Set<Uri>> watch() => (_db.selectOnly(_table)..addColumns([_table.uri]))
      .map((row) => Uri.tryParse(row.read(_table.uri) ?? ''))
      .watch()
      .map((uris) => {...uris.nonNulls});

  @override
  Future<Uint8List?> imageOf(Uri uri) async {
    final row = await (_db.select(
      _table,
    )..where((row) => row.uri.equals('$uri'))).getSingleOrNull();
    return row?.image;
  }

  @override
  Future<void> keep(Uri uri, Uint8List image) => _db
      .into(_table)
      .insertOnConflictUpdate(
        DownloadArtworkEntriesCompanion.insert(uri: '$uri', image: image),
      );
}
