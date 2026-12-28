import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/application/create_playlist.dart';
import 'package:ytmusic_client/features/library/domain/playlist_creation.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';

final class _Creations implements PlaylistCreations {
  final created = <PlaylistDraft>[];

  @override
  Future<void> create(PlaylistDraft draft) async => created.add(draft);

  @override
  Stream<List<PendingPlaylist>> watchPending() => const Stream.empty();
}

void main() {
  test('should hand the playlist to the creations of the device', () async {
    final creations = _Creations();
    final title = PlaylistTitle.create('Road trip');
    final draft = PlaylistDraft(
      title: title.fold((t) => t, (_) => throw StateError('valid title')),
    );

    await CreatePlaylist(creations)(draft);

    expect(creations.created, [draft]);
  });
}
