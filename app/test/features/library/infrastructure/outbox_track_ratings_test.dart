import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/track_rating.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_track_ratings.dart';

import '../../auth/application/auth_fakes.dart';
import '../library_samples.dart';
import '../playlist_edit_steps.dart';

typedef _Setup = ({
  OutboxTrackRatings ratings,
  MemoryKeptLibrary kept,
  MemoryOutbox outbox,
});

Future<_Setup> _with(Library? library) async {
  final kept = MemoryKeptLibrary();
  if (library != null) await kept.keep(library);
  final outbox = MemoryOutbox();
  return (
    ratings: OutboxTrackRatings(kept, outbox, FakeClock()),
    kept: kept,
    outbox: outbox,
  );
}

void main() {
  test('should apply a like to the kept library at once', () async {
    final setup = await _with(Library(syncedAt: syncedAt));

    await setup.ratings.rate(TrackRating(track: getLucky, liked: true));

    final library = await setup.kept.watch().first;
    expect([for (final t in library!.likedTracks) t.title], ['Get Lucky']);
    expect(library.syncedAt, syncedAt);
  });

  test('should queue the rating to send, with the track', () async {
    final setup = await _with(null);

    await setup.ratings.rate(TrackRating(track: getLucky, liked: true));

    final change = (await setup.outbox.pending()).single;
    expect(
      (change.operation, change.target, change.createdAt),
      (trackRatingOperation, '5NV6Rdv1a3I', testNow),
    );
    expect(await setup.kept.watch().first, isNull);
  });

  test('should give back the pending ratings with their track', () async {
    final setup = await _with(null);
    await setup.ratings.rate(TrackRating(track: getLucky, liked: true));
    await setup.ratings.rate(TrackRating(track: giveLifeBack, liked: false));

    final pending = await setup.ratings.pending();

    expect([for (final r in pending) r.liked], [true, false]);
    final lucky = pending.first.track;
    expect((lucky.id, lucky.title), (getLucky.id, 'Get Lucky'));
    expect(lucky.artists, const [Credit('Daft Punk')]);
    expect((lucky.duration, lucky.artwork), (getLucky.duration, art));
    expect((await setup.ratings.watchPending().first).length, 2);
  });

  test('should leave out failed and unreadable changes', () async {
    final setup = await _with(null);
    await setup.ratings.rate(TrackRating(track: getLucky, liked: true));
    await setup.outbox.markFailed((await setup.outbox.pending()).single.id);
    await setup.outbox.put(
      operation: trackRatingOperation,
      target: 'IluRBvnYMoY',
      payload: 'not json',
      at: testNow,
    );
    await setup.outbox.put(
      operation: 'other',
      target: 'IluRBvnYMoY',
      payload: '{}',
      at: testNow,
    );

    expect(await setup.ratings.pending(), isEmpty);
    expect(await setup.ratings.watchPending().first, isEmpty);
  });
}
