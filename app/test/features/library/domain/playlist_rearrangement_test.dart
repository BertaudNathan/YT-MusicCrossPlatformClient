import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/domain/edited_playlists.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/domain/playlist_rearrangement.dart';

import '../library_samples.dart';

/// Playlist dont chaque ligne porte une lettre.
PlaylistDetails _of(String rows) => PlaylistDetails(
  playlist: running,
  syncedAt: syncedAt,
  tracks: [for (final row in rows.split('')) onRow(luckyInPlaylist, row)],
);

PlaylistRow _row(String row) => onRow(luckyInPlaylist, row).row;

String _rowsOf(List<PlaylistTrack> tracks) =>
    [for (final track in tracks) track.rowId!.value].join();

PlaylistRearrangement _start(String rows, [String selected = '']) =>
    PlaylistRearrangement.of(
      _of(rows),
      selected: {
        for (final row in selected.split('').where((r) => r != '')) _row(row),
      },
    );

void main() {
  test('should change nothing at first', () {
    final start = _start('abc');

    expect(_rowsOf(start.tracks), 'abc');
    expect(start.edits, isEmpty);
    expect(start.selected, isEmpty);
  });

  test('should select and unselect rows', () {
    final both = _start('abc').toggled(_row('a')).toggled(_row('c'));

    expect(_rowsOf(both.chosen), 'ac');
    expect(_rowsOf(both.toggled(_row('a')).chosen), 'c');
    expect(_rowsOf(both.selecting([_row('a'), _row('b')]).chosen), 'abc');
  });

  for (final (selected, from, to, expected) in [
    ('', 0, 2, 'bcade'),
    ('', 4, 0, 'eabcd'),
    // La ligne glissée n'est pas choisie : elle seule se déplace.
    ('ab', 4, 0, 'eabcd'),
    ('ac', 0, 4, 'bdeac'),
    ('ac', 2, 4, 'bdeac'),
    ('bd', 3, 0, 'bdace'),
    ('ae', 0, 2, 'bcaed'),
  ]) {
    test('should drop row $from at $to with "$selected" selected', () {
      final moved = _start('abcde', selected).moved(from, to);

      expect(_rowsOf(moved.tracks), expected);
      expect(moved.selected, hasLength(selected.length));
    });
  }

  for (final (selected, index, step, expected) in [
    ('', 1, 1, 'acbde'),
    ('', 1, -1, 'bacde'),
    ('', 0, -1, 'abcde'),
    ('bc', 1, 1, 'adbce'),
    ('bc', 2, -1, 'bcade'),
    ('de', 3, 1, 'abcde'),
  ]) {
    test('should shift row $index by $step with "$selected" selected', () {
      final shifted = _start('abcde', selected).shifted(index, step);

      expect(_rowsOf(shifted.tracks), expected);
    });
  }

  test('should remove rows and forget their selection', () {
    final left = _start('abcd', 'ab').without({_row('b'), _row('d')});

    expect((_rowsOf(left.tracks), _rowsOf(left.chosen)), ('ac', 'a'));
    expect(
      [for (final e in left.edits) e.runtimeType],
      [PlaylistRemoval, PlaylistRemoval],
    );
  });

  test('should send as few moves as possible', () {
    // Un seul titre a bougé, en plusieurs fois.
    final moved = _start('abcde').moved(0, 1).moved(1, 4);

    final [edit as PlaylistMove] = moved.edits;
    expect((edit.track.row, edit.after), (_row('a'), _row('e')));
    expect(moved.moved(4, 0).edits, isEmpty);
  });

  test('should send edits that give the order shown', () {
    final random = Random(7);
    final all = _of('abcdefghijklmnop');
    for (var round = 0; round < 200; round++) {
      final kept = [...all.tracks]
        ..shuffle(random)
        ..length = random.nextInt(17);
      final removed = {for (final t in all.tracks) t.row}
          .difference({for (final t in kept) t.row});
      var draft = PlaylistRearrangement.of(all).without(removed);
      for (final (index, track) in kept.indexed) {
        final from = draft.tracks.indexWhere((t) => t.row == track.row);
        draft = draft.moved(from, index);
      }

      expect(_rowsOf(draft.tracks), _rowsOf(kept));
      expect(_rowsOf(all.edited(draft.edits)!.tracks), _rowsOf(kept));
    }
  });

  test('should keep the other copies whose rows are not known', () {
    final details = PlaylistDetails(
      playlist: running,
      syncedAt: syncedAt,
      tracks: [luckyInPlaylist, giveInPlaylist, luckyInPlaylist],
    );

    final draft = PlaylistRearrangement.of(details).withoutAt(0);

    final [edit] = draft.edits.whereType<PlaylistRemoval>().toList();
    expect((edit.track.id, edit.keep), (luckyInPlaylist.id, 1));
  });

  test('should survive a sync', () {
    final draft = _start('abcd', 'bd').without({_row('a')}).moved(0, 2);
    expect(_rowsOf(draft.tracks), 'cbd');

    final synced = draft.rebased(_of('xabce'));

    expect(_rowsOf(synced.chosen), 'b');
    expect(_rowsOf(synced.tracks), isNot(contains('a')));
    expect({..._rowsOf(synced.tracks).split('')}, {'x', 'b', 'c', 'e'});
  });
}
