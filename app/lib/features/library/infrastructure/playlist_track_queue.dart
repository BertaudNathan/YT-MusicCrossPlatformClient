import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_track_payload.dart';

/// Modification d'un titre dans la file d'envoi.
typedef QueuedTrackEdit = ({PendingChange change, PlaylistTrackEdit edit});

/// Modifications des titres d'une playlist dans la file d'envoi. Chacune
/// compte, dans l'ordre : contrairement à celles de la playlist, elle n'en
/// remplace pas une autre en attente (ADR 0025).
final class PlaylistTrackQueue {
  const new(this._outbox, this._clock);

  final Outbox _outbox;
  final Clock _clock;

  /// Modifications des titres de la playlist [id], refusées comprises.
  Future<List<QueuedTrackEdit>> of(LibraryId id) async => [
    for (final change in await _outbox.watch().first)
      if (playlistEditOf(change) case final PlaylistTrackEdit edit
          when edit.id == id)
        (change: change, edit: edit),
  ];

  /// Met [edits] en file, tous de la même playlist. Les modifications
  /// refusées des mêmes lignes sont oubliées : réessayées, elles les
  /// annuleraient.
  Future<void> addAll(List<PlaylistTrackEdit> edits) async {
    if (edits.isEmpty) return;
    final queued = await of(edits.first.id);
    await _dropLastMove(queued, edits.first);
    final known = <LibraryId, List<QueuedTrackEdit>>{};
    for (final each in queued) {
      known.putIfAbsent(each.edit.track.id, () => []).add(each);
    }
    final targets = {for (final each in queued) each.change.target};
    for (final edit in edits) {
      await _forgetRefused(known[edit.track.id] ?? const [], edit.track.row);
      await _put(edit, targets);
    }
  }

  Future<void> _put(PlaylistTrackEdit edit, Set<String> targets) {
    final base = '${edit.id.value}/${edit.track.id.value}';
    var target = base;
    for (var n = 2; !targets.add(target); n++) {
      target = '$base/$n';
    }
    return _outbox.put(
      operation: playlistTrackOperation(edit),
      target: target,
      payload: playlistTrackPayload(edit),
      at: _clock.now(),
    );
  }

  Future<void> _forgetRefused(
    List<QueuedTrackEdit> known,
    PlaylistRow row,
  ) async {
    for (final (:change, :edit) in known) {
      if (change.failed && sameRow(edit.track.row, row)) {
        await _outbox.remove(change.id);
      }
    }
  }

  /// Déplacer deux fois de suite le même titre : seule la dernière place
  /// compte. Après une autre modification, qui a pu s'appuyer sur la
  /// première, les deux sont envoyées.
  Future<void> _dropLastMove(
    List<QueuedTrackEdit> queued,
    PlaylistTrackEdit next,
  ) async {
    final last = queued.where((each) => !each.change.failed).lastOrNull;
    if (next is! PlaylistMove || last?.edit is! PlaylistMove) return;
    if (last!.edit.track.row == next.track.row) {
      await _outbox.remove(last.change.id);
    }
  }
}
