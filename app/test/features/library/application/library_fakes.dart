import 'dart:async';

import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/library_repository.dart';
import 'package:ytmusic_client/features/library/domain/playlist_creation.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/domain/playlist_repository.dart';
import 'package:ytmusic_client/features/library/domain/track_rating.dart';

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

/// Dépôt de playlists factice : `kept` sont les playlists gardées ; la
/// synchronisation renvoie `next` (un succès la garde, `notFound` l'oublie),
/// une fois `gate` complété.
final class FakePlaylistRepository implements PlaylistRepository {
  new({Iterable<PlaylistDetails> kept = const [], this.next})
    : kept = {for (final details in kept) details.playlist.id: details};

  final Map<LibraryId, PlaylistDetails> kept;
  Result<PlaylistDetails, LibraryFailure>? next;

  /// Vrai si la playlist gardée est assez récente, quel que soit l'âge permis.
  bool recent = false;

  /// Âges permis demandés.
  final asked = <Duration>[];

  @override
  Future<bool> isRecent(LibraryId id, {required Duration within}) async {
    asked.add(within);
    return recent;
  }

  /// Retient la synchronisation tant qu'il n'est pas complété.
  Completer<void>? gate;
  final synced = <LibraryId>[];
  final _changes = StreamController<LibraryId>.broadcast();

  @override
  Stream<PlaylistDetails?> watch(LibraryId id) async* {
    yield kept[id];
    yield* _changes.stream
        .where((changed) => changed == id)
        .map((_) => kept[id]);
  }

  @override
  Future<Result<PlaylistDetails, LibraryFailure>> sync(LibraryId id) async {
    synced.add(id);
    await gate?.future;
    final result = next ?? const Err(LibraryFailure.unexpected);
    switch (result) {
      case Success(:final value):
        kept[id] = value;
      case Err(failure: LibraryFailure.notFound):
        kept.remove(id);
      case Err():
        return result;
    }
    _changes.add(id);
    return result;
  }
}

/// Notes factices : retient les notes données, toutes en attente d'envoi.
final class FakeTrackRatings implements TrackRatings {
  final rated = <TrackRating>[];
  final _changes = StreamController<List<TrackRating>>.broadcast();

  @override
  Future<void> rate(TrackRating rating) async {
    rated.add(rating);
    _changes.add(List.of(rated));
  }

  @override
  Future<List<TrackRating>> pending() async => List.of(rated);

  @override
  Stream<List<TrackRating>> watchPending() async* {
    yield List.of(rated);
    yield* _changes.stream;
  }
}

/// Créations factices : retient les playlists créées ; [pending] est la
/// liste des créations en attente montrée.
final class FakePlaylistCreations implements PlaylistCreations {
  new([this.pending = const []]);

  final List<PendingPlaylist> pending;
  final created = <PlaylistDraft>[];

  @override
  Future<void> create(PlaylistDraft draft) async => created.add(draft);

  @override
  Stream<List<PendingPlaylist>> watchPending() => Stream.value(pending);
}

/// Modifications factices : retient ce qui est modifié et supprimé.
final class FakePlaylistEdits implements PlaylistEdits {
  new([this.waiting = const []]);

  /// Modifications pas encore envoyées.
  final List<PlaylistEdit> waiting;
  final updated = <(LibraryId, PlaylistDraft)>[];
  final deleted = <LibraryPlaylist>[];
  final added = <(LibraryId, PlaylistTrack)>[];
  final removed = <(LibraryId, PlaylistRow, int)>[];
  final moved = <(LibraryId, PlaylistRow, PlaylistRow?)>[];

  /// Le titre est déjà dans la playlist choisie.
  bool alreadyThere = false;

  @override
  Future<bool> add(LibraryPlaylist playlist, PlaylistTrack track) async {
    if (alreadyThere) return false;
    added.add((playlist.id, track));
    return true;
  }

  @override
  Future<void> remove(
    LibraryPlaylist playlist,
    PlaylistTrack track, {
    int keep = 0,
  }) async => removed.add((playlist.id, track.row, keep));

  @override
  Future<void> move(
    LibraryPlaylist playlist,
    PlaylistTrack track, {
    required PlaylistRow? after,
  }) async => moved.add((playlist.id, track.row, after));

  @override
  Future<void> update(LibraryId id, PlaylistDraft draft) async =>
      updated.add((id, draft));

  @override
  Future<void> delete(LibraryPlaylist playlist) async => deleted.add(playlist);

  @override
  Future<List<PlaylistEdit>> pending() async => waiting;
}
