import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';

/// Images dans la base chiffrée de l'espace du compte (ADR 0006) :
/// retrouvées après une relance, effacées avec l'espace ou avec leur
/// playlist quand elle quitte la bibliothèque. Une image relue est revalidée.
final class DriftKeptPlaylistImages implements KeptPlaylistImages {
  const new(this._db);

  final SpaceDatabase _db;

  @override
  Stream<Map<LibraryId, PlaylistImage>> watch() => _db
      .select(_db.playlistImageEntries)
      .watch()
      .map(
        (rows) => {
          for (final row in rows)
            if (_read(row) case (final id, final image)) id: image,
        },
      );

  @override
  Future<void> keep(LibraryId id, PlaylistImage image) => _db
      .into(_db.playlistImageEntries)
      .insertOnConflictUpdate(
        PlaylistImageEntriesCompanion.insert(
          playlistId: id.value,
          image: image.bytes,
        ),
      );

  @override
  Future<void> forget(LibraryId id) => (_db.delete(
    _db.playlistImageEntries,
  )..where((row) => row.playlistId.equals(id.value))).go();

  static (LibraryId, PlaylistImage)? _read(PlaylistImageRow row) {
    final id = libraryIdOf(LibraryItemKind.playlist, row.playlistId);
    final image = PlaylistImage.create(row.image).fold((i) => i, (_) => null);
    return id == null || image == null ? null : (id, image);
  }
}
