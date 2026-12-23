import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_creation.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_creations.dart';

import '../../auth/application/auth_fakes.dart';
import '../playlist_samples.dart';

typedef _Setup = ({OutboxPlaylistCreations creations, MemoryOutbox outbox});

_Setup _setup() {
  final outbox = MemoryOutbox();
  var next = 0;
  String key() => '3f6c2b9e-8a1d-4c5e-9b7a-2d4e6f8a0b1${next++}';
  return (
    creations: OutboxPlaylistCreations(outbox, FakeClock(), newKey: key),
    outbox: outbox,
  );
}

void main() {
  test('should queue each creation under its own key', () async {
    final (:creations, :outbox) = _setup();

    await creations.create(sampleDraft());
    await creations.create(sampleDraft());

    final changes = await outbox.pending();
    expect(
      [for (final c in changes) c.operation],
      [playlistCreationOperation, playlistCreationOperation],
    );
    expect(
      [for (final c in changes) c.target],
      [
        '3f6c2b9e-8a1d-4c5e-9b7a-2d4e6f8a0b10',
        '3f6c2b9e-8a1d-4c5e-9b7a-2d4e6f8a0b11',
      ],
    );
    expect(changes.first.createdAt, testNow);
  });

  test('should read back the queued playlist, image included', () async {
    final (:creations, outbox: _) = _setup();

    await creations.create(sampleDraft(withImage: true));

    final [pending] = await creations.watchPending().first;
    expect(pending.key, '3f6c2b9e-8a1d-4c5e-9b7a-2d4e6f8a0b10');
    expect(pending.draft.title.value, 'Road trip');
    expect(pending.draft.description.value, 'For the car');
    expect(pending.draft.visibility, PlaylistVisibility.unlisted);
    expect(pending.draft.image?.bytes, samplePng);
    expect(pending.draft.image?.mimeType, 'image/png');
  });

  test('should not list a refused creation nor other changes', () async {
    final (:creations, :outbox) = _setup();
    await creations.create(sampleDraft());
    await outbox.markFailed((await outbox.pending()).single.id);
    await outbox.put(
      operation: 'track.rating',
      target: 'x',
      payload: '{}',
      at: testNow,
    );

    expect(await creations.watchPending().first, isEmpty);
  });

  test('should read nothing from an unreadable or invalid creation', () {
    PendingChange change(String payload) => PendingChange(
      id: 'x',
      operation: playlistCreationOperation,
      target: 'k',
      payload: payload,
      createdAt: testNow,
    );
    final invalid = {'title': '', 'description': '', 'visibility': 'private'};
    final badImage = {
      'title': 'A',
      'description': '',
      'visibility': 'private',
      'image': {
        'mimeType': 'image/png',
        'bytes': base64Encode([1, 2, 3]),
      },
    };

    expect(pendingPlaylistOf(change('not json')), isNull);
    expect(pendingPlaylistOf(change(jsonEncode(invalid))), isNull);
    expect(pendingPlaylistOf(change(jsonEncode(badImage))), isNull);
    expect(
      pendingPlaylistOf(
        change(jsonEncode({...invalid, 'title': 'A', 'visibility': 'secret'})),
      ),
      isNull,
    );
  });
}
