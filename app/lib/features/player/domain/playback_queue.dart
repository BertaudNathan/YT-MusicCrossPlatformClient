import 'dart:math';

import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/player/domain/queue_entry.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

export 'package:ytmusic_client/features/player/domain/queue_entry.dart';
export 'package:ytmusic_client/features/player/domain/queue_skips.dart';

/// File de lecture : des titres, celui en cours, l'aléatoire et la
/// répétition. Immuable ; chaque changement donne une nouvelle file.
@immutable
final class PlaybackQueue {
  const new _(
    this.entries,
    this.index, {
    required this.nextKey,
    this.original,
    this.repeat = PlaybackRepeat.off,
  });

  /// Titres suivants préparés d'avance.
  static const readyAhead = 10;

  /// Titres précédents gardés prêts, pour revenir en arrière sans attendre.
  static const readyBehind = 2;

  /// File de [tracks] commençant au titre [index] ; `null` si la liste est
  /// vide ou l'index hors de la liste.
  static PlaybackQueue? startingAt(List<QueuedTrack> tracks, int index) {
    if (index < 0 || index >= tracks.length) return null;
    return PlaybackQueue._(
      List.unmodifiable([
        for (var i = 0; i < tracks.length; i++)
          QueueEntry(key: i, track: tracks[i]),
      ]),
      index,
      nextKey: tracks.length,
    );
  }

  /// Places de la file, dans l'ordre de lecture.
  final List<QueueEntry> entries;

  /// Position du titre en cours.
  final int index;

  /// Clé de la prochaine place ajoutée.
  final int nextKey;

  /// Ordre d'avant l'aléatoire, retrouvé quand on le désactive ; `null` sans
  /// aléatoire.
  final List<QueueEntry>? original;

  final PlaybackRepeat repeat;

  /// Titres, dans l'ordre de lecture.
  List<QueuedTrack> get tracks =>
      List.unmodifiable(entries.map((entry) => entry.track));

  QueuedTrack get current => entries[index].track;

  bool get shuffled => original != null;

  bool get hasNext =>
      index < entries.length - 1 || repeat == PlaybackRepeat.all;

  bool get hasPrevious => index > 0 || repeat == PlaybackRepeat.all;

  /// File placée sur le titre suivant (le premier après le dernier si la
  /// file se répète) ; `null` à la fin.
  PlaybackQueue? next() => hasNext ? _at((index + 1) % entries.length) : null;

  /// File placée sur le titre précédent ; `null` au début.
  PlaybackQueue? previous() =>
      hasPrevious ? _at((index - 1 + entries.length) % entries.length) : null;

  /// File placée sur le titre [position] ; `null` hors de la file.
  PlaybackQueue? jumpTo(int position) => _has(position) ? _at(position) : null;

  /// [track] joué juste après le titre en cours.
  PlaybackQueue playNext(QueuedTrack track) {
    final entry = QueueEntry(key: nextKey, track: track);
    final currentKey = entries[index].key;
    return _with(
      [...entries]..insert(index + 1, entry),
      original: original == null
          ? null
          : _insertedAfter(original!, currentKey, entry),
    );
  }

  /// [track] ajouté à la fin de la file.
  PlaybackQueue add(QueuedTrack track) {
    final entry = QueueEntry(key: nextKey, track: track);
    return _with([
      ...entries,
      entry,
    ], original: original == null ? null : [...original!, entry]);
  }

  /// File sans le titre [position] ; `null` pour le titre en cours ou hors
  /// de la file.
  PlaybackQueue? removeAt(int position) {
    if (!_has(position) || position == index) return null;
    final key = entries[position].key;
    return _with(
      [...entries]..removeAt(position),
      index: position < index ? index - 1 : index,
      original: original?.where((e) => e.key != key).toList(),
    );
  }

  /// File où le titre [from] passe à la place [to] ; le titre en cours reste
  /// en cours. `null` hors de la file.
  PlaybackQueue? move(int from, int to) {
    if (!_has(from) || !_has(to)) return null;
    final reordered = [...entries];
    final moved = reordered.removeAt(from);
    reordered.insert(to, moved);
    final currentKey = entries[index].key;
    return _with(
      reordered,
      index: reordered.indexWhere((entry) => entry.key == currentKey),
      original: original,
    );
  }

  /// File dont les titres à venir sont mélangés.
  PlaybackQueue shuffle(Random random) {
    if (shuffled) return this;
    final upcoming = entries.sublist(index + 1)..shuffle(random);
    return _with([...entries.take(index + 1), ...upcoming], original: entries);
  }

  /// File rendue à son ordre d'avant l'aléatoire, sur le même titre.
  PlaybackQueue unshuffle() {
    final ordered = original;
    if (ordered == null) return this;
    final currentKey = entries[index].key;
    return _with(
      ordered,
      index: ordered.indexWhere((entry) => entry.key == currentKey),
      original: null,
    );
  }

  PlaybackQueue withRepeat(PlaybackRepeat mode) => PlaybackQueue._(
    entries,
    index,
    nextKey: nextKey,
    original: original,
    repeat: mode,
  );

  /// Titres à garder prêts, par priorité : le titre en cours, les
  /// [readyAhead] suivants, puis les [readyBehind] précédents ; chacun une
  /// fois. La file qui se répète continue au début.
  List<TrackId> readyWindow() {
    final ids = <TrackId>{entries[index].track.id};
    var ahead = this;
    for (var i = 0; i < readyAhead; i++) {
      final next = ahead.next();
      if (next == null || next.index == index) break;
      ahead = next;
      ids.add(next.current.id);
    }
    for (var i = 1; i <= readyBehind && index - i >= 0; i++) {
      ids.add(entries[index - i].track.id);
    }
    return List.unmodifiable(ids);
  }

  bool _has(int position) => position >= 0 && position < entries.length;

  PlaybackQueue _at(int position) => PlaybackQueue._(
    entries,
    position,
    nextKey: nextKey,
    original: original,
    repeat: repeat,
  );

  PlaybackQueue _with(
    List<QueueEntry> entries, {
    required List<QueueEntry>? original,
    int? index,
  }) => PlaybackQueue._(
    List.unmodifiable(entries),
    index ?? this.index,
    nextKey: nextKey + 1,
    original: original == null ? null : List.unmodifiable(original),
    repeat: repeat,
  );

  static List<QueueEntry> _insertedAfter(
    List<QueueEntry> list,
    int key,
    QueueEntry entry,
  ) {
    final at = list.indexWhere((e) => e.key == key);
    return [...list]..insert(at + 1, entry);
  }
}

/// File enregistrée rendue telle quelle (US-PLAYER-06) ; `null` si elle est
/// incohérente : vide, titre en cours hors de la file, clés en double, ordre
/// d'avant l'aléatoire avec d'autres places.
PlaybackQueue? restorePlaybackQueue({
  required List<QueueEntry> entries,
  required int index,
  List<QueueEntry>? original,
  PlaybackRepeat repeat = PlaybackRepeat.off,
}) {
  if (index < 0 || index >= entries.length) return null;
  final keys = {for (final entry in entries) entry.key};
  if (keys.length != entries.length) return null;
  if (original != null && !_sameKeys(original, keys)) return null;
  return PlaybackQueue._(
    List.unmodifiable(entries),
    index,
    nextKey: keys.reduce(max) + 1,
    original: original == null ? null : List.unmodifiable(original),
    repeat: repeat,
  );
}

bool _sameKeys(List<QueueEntry> entries, Set<int> keys) {
  final others = {for (final entry in entries) entry.key};
  return entries.length == keys.length &&
      others.length == keys.length &&
      others.containsAll(keys);
}
