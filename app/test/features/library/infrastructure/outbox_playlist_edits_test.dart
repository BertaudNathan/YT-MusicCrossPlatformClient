import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlists.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_edits.dart';

import '../../auth/application/auth_fakes.dart';
import '../library_samples.dart';
import '../playlist_samples.dart';

final class _Device {
  final outbox = MemoryOutbox();
  final library = MemoryKeptLibrary();
  final playlists = MemoryKeptPlaylists();
  final images = MemoryKeptPlaylistImages();

  late final edits = OutboxPlaylistEdits(outbox, FakeClock(), (
    library: library,
    playlists: playlists,
    images: images,
  ));

  static Future<_Device> withSamples() async {
    final device = _Device();
    await device.library.keep(sampleLibrary);
    await device.playlists.keep(samplePlaylist);
    return device;
  }

  Future<List<String>> titles() async => [
    for (final p in (await library.watch().first)!.playlists) p.title,
  ];
}

PendingChange _change(String operation, String target, String payload) =>
    PendingChange(
      id: 'x',
      operation: operation,
      target: target,
      payload: payload,
      createdAt: testNow,
    );

void main() {
  test('should edit the playlist on the device at once', () async {
    final device = await _Device.withSamples();

    await device.edits.update(running.id, sampleDraft(withImage: true));

    expect(await device.titles(), ['Road trip', 'Soirée']);
    final open = await device.playlists.watch(running.id).first;
    expect(open?.playlist.title, 'Road trip');
    expect(open?.description, 'For the car');
    final images = await device.images.watch().first;
    expect(images[running.id]?.bytes, samplePng);
  });

  test('should queue the update, readable again', () async {
    final device = await _Device.withSamples();

    await device.edits.update(running.id, sampleDraft(withImage: true));

    final [change] = await device.outbox.pending();
    expect(
      (change.operation, change.target),
      (playlistUpdateOperation, running.id.value),
    );
    final [edit] = await device.edits.pending();
    final draft = (edit as PlaylistUpdate).draft;
    expect((edit.id, draft.title.value), (running.id, 'Road trip'));
    expect(draft.image?.bytes, samplePng);
  });

  test(
    'should still send the image of an update replaced by another',
    () async {
      final device = await _Device.withSamples();
      await device.edits.update(running.id, sampleDraft(withImage: true));

      await device.edits.update(running.id, sampleDraft());

      final [edit] = await device.edits.pending();
      expect((edit as PlaylistUpdate).draft.image?.bytes, samplePng);
    },
  );

  test('should delete the playlist and its image from the device', () async {
    final device = await _Device.withSamples();
    await device.images.keep(running.id, sampleImage());

    await device.edits.delete(running);

    expect(await device.titles(), ['Soirée']);
    expect(await device.playlists.watch(running.id).first, isNull);
    expect(await device.images.watch().first, isEmpty);
  });

  test('should drop a refused update with the deleted playlist', () async {
    final device = await _Device.withSamples();
    await device.edits.update(running.id, sampleDraft());
    final [update] = await device.outbox.pending();
    await device.outbox.markFailed(update.id);

    await device.edits.delete(running);

    final [left] = await device.outbox.watch().first;
    expect(left.operation, playlistDeletionOperation);
  });

  test('should only send the deletion of a playlist edited before', () async {
    final device = await _Device.withSamples();
    await device.edits.update(running.id, sampleDraft());
    await device.edits.update(party.id, sampleDraft());

    await device.edits.delete(running);

    final edits = await device.edits.pending();
    expect(
      [for (final e in edits) (e.runtimeType, e.id)],
      [(PlaylistUpdate, party.id), (PlaylistDeletion, running.id)],
    );
    expect((edits.last as PlaylistDeletion).title, 'Pour courir');
  });

  test('should queue the edit without a kept library', () async {
    final device = _Device();

    await device.edits.update(running.id, sampleDraft());

    expect(await device.edits.pending(), hasLength(1));
    expect(await device.library.watch().first, isNull);
  });

  test('should read nothing from an unreadable or unrelated change', () {
    const update = '{"title":"A","description":"","visibility":"private"}';
    final id = running.id.value;

    expect(playlistEditOf(_change('playlist.update', id, update)), isNotNull);
    expect(playlistEditOf(_change('playlist.update', id, '{}')), isNull);
    expect(playlistEditOf(_change('playlist.update', '?', update)), isNull);
    expect(playlistEditOf(_change('playlist.delete', id, 'no json')), isNull);
    expect(playlistEditOf(_change('playlist.delete', id, '{}')), isNull);
    expect(playlistEditOf(_change('playlist.create', id, update)), isNull);
  });
}
