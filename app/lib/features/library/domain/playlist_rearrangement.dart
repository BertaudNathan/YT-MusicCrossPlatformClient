import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/library/domain/edited_playlists.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';

/// Brouillon des titres d'une playlist (US-PLAYLIST-03) : lignes choisies,
/// déplacées et retirées, sans rien enregistrer. [edits] dit ensuite ce qui
/// a changé, en aussi peu de modifications que possible.
@immutable
final class PlaylistRearrangement {
  const new _(this._playlist, this._before, this.tracks, this.selected);

  factory of(PlaylistDetails details, {Set<PlaylistRow> selected = const {}}) =>
      PlaylistRearrangement._(
        details.playlist,
        details.tracks,
        details.tracks,
        selected,
      );

  final LibraryPlaylist _playlist;
  final List<PlaylistTrack> _before;

  /// Titres dans leur nouvel ordre.
  final List<PlaylistTrack> tracks;

  /// Lignes choisies.
  final Set<PlaylistRow> selected;

  /// Titres choisis, dans l'ordre de la playlist.
  List<PlaylistTrack> get chosen => [
    for (final track in tracks)
      if (selected.contains(track.row)) track,
  ];

  /// Choisit la ligne [row], ou ne la choisit plus.
  PlaylistRearrangement toggled(PlaylistRow row) => _with(
    selected: selected.contains(row)
        ? selected.difference({row})
        : {...selected, row},
  );

  /// Choisit aussi [rows].
  PlaylistRearrangement selecting(Iterable<PlaylistRow> rows) =>
      _with(selected: {...selected, ...rows});

  /// Retire [rows].
  PlaylistRearrangement without(Set<PlaylistRow> rows) => _with(
    tracks: [
      for (final track in tracks)
        if (!rows.contains(track.row)) track,
    ],
    selected: selected.difference(rows),
  );

  /// Retire la ligne à la place [index], et elle seule.
  PlaylistRearrangement withoutAt(int index) {
    final left = [...tracks]..removeAt(index);
    final rows = {for (final track in left) track.row};
    return _with(tracks: left, selected: selected.intersection(rows));
  }

  /// Dépose la ligne [from] à la place [to], comptée sans elle. Si elle est
  /// choisie, les autres lignes choisies la suivent, dans leur ordre.
  PlaylistRearrangement moved(int from, int to) {
    final block = _blockOf(from);
    final others = [...tracks]..removeAt(from);
    final place = others.take(to).where((t) => !block.contains(t.row)).length;
    return _placed(block, place);
  }

  /// Décale la ligne [index], ou toutes celles choisies avec elle, de [step].
  PlaylistRearrangement shifted(int index, int step) {
    final block = _blockOf(index);
    final first = tracks.indexWhere((track) => block.contains(track.row));
    final others = tracks.length - block.length;
    return _placed(block, (first + step).clamp(0, others));
  }

  Set<PlaylistRow> _blockOf(int index) {
    final row = tracks[index].row;
    return selected.contains(row) ? selected : {row};
  }

  PlaylistRearrangement _placed(Set<PlaylistRow> block, int place) {
    bool inBlock(PlaylistTrack track) => block.contains(track.row);
    final others = [...tracks.where((track) => !inBlock(track))];
    return _with(tracks: others..insertAll(place, tracks.where(inBlock)));
  }

  /// Le même brouillon sur [details], synchronisée entre-temps.
  PlaylistRearrangement rebased(PlaylistDetails details) {
    final tracks = details.edited(edits)?.tracks ?? const [];
    return PlaylistRearrangement._(
      details.playlist,
      details.tracks,
      tracks,
      selected.intersection({for (final track in tracks) track.row}),
    );
  }

  PlaylistRearrangement _with({
    List<PlaylistTrack>? tracks,
    Set<PlaylistRow>? selected,
  }) => PlaylistRearrangement._(
    _playlist,
    _before,
    tracks ?? this.tracks,
    selected ?? this.selected,
  );

  /// Ce qui a changé : les retraits, puis les déplacements, à appliquer dans
  /// l'ordre. Chacun coûte une écriture chez YouTube.
  List<PlaylistTrackEdit> get edits {
    final places = <PlaylistRow, List<int>>{};
    for (final (index, track) in _before.indexed) {
      places.putIfAbsent(track.row, () => []).add(index);
    }
    final ranks = [for (final t in tracks) places[t.row]!.removeAt(0)];
    final gone = [for (final left in places.values) ...left]..sort();
    return [..._removals(gone), ..._moves(ranks)];
  }

  List<PlaylistRemoval> _removals(List<int> gone) {
    final unknown = <LibraryId>{};
    return [
      for (final track in gone.map((index) => _before[index]))
        // Sans ligne connue, un seul retrait dit combien de copies restent.
        if (track.rowId != null || unknown.add(track.id))
          PlaylistRemoval(
            id: _playlist.id,
            title: _playlist.title,
            track: track,
            keep: tracks.where((left) => left.id == track.id).length,
          ),
    ];
  }

  /// Les lignes restées dans le même ordre entre elles ne bougent pas ; de
  /// gauche à droite, chacune des autres se place après sa voisine.
  List<PlaylistMove> _moves(List<int> ranks) {
    final steady = _longestIncreasing(ranks);
    return [
      for (final (index, track) in tracks.indexed)
        if (!steady.contains(index)) _moveTo(index, track),
    ];
  }

  /// Déplacement de [track] à la place qu'il a ici.
  PlaylistMove moveOf(PlaylistTrack track) {
    return _moveTo(tracks.indexOf(track), track);
  }

  PlaylistMove _moveTo(int index, PlaylistTrack track) => PlaylistMove(
    id: _playlist.id,
    title: _playlist.title,
    track: track,
    after: index == 0 ? null : tracks[index - 1].row,
  );
}

/// Places d'une plus longue suite croissante de [values].
Set<int> _longestIncreasing(List<int> values) {
  // `ends[n]` : place où finit la meilleure suite de `n + 1` valeurs.
  final ends = <int>[];
  final previous = <int?>[];
  for (final (index, value) in values.indexed) {
    var low = 0;
    var high = ends.length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      values[ends[middle]] < value ? low = middle + 1 : high = middle;
    }
    previous.add(low == 0 ? null : ends[low - 1]);
    low == ends.length ? ends.add(index) : ends[low] = index;
  }
  final steady = <int>{};
  for (var at = ends.lastOrNull; at != null; at = previous[at]) {
    steady.add(at);
  }
  return steady;
}
