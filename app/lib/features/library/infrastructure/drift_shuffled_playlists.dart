import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/shuffled_playlists.dart';

/// Dans les réglages de l'espace du compte (ADR 0006). Une playlist lue dans
/// l'ordre n'y laisse rien.
final class DriftShuffledPlaylists implements ShuffledPlaylists {
  const new(this._db);

  final SpaceDatabase _db;

  @override
  Future<bool> isShuffled(LibraryId playlist) async =>
      await _db.setting(_nameOf(playlist)) != null;

  @override
  Future<void> setShuffled(LibraryId playlist, {required bool shuffled}) =>
      shuffled
      ? _db.saveSetting(_nameOf(playlist), 'true')
      : _db.removeSetting(_nameOf(playlist));

  static String _nameOf(LibraryId playlist) =>
      'playlist_shuffled:${playlist.value}';
}
