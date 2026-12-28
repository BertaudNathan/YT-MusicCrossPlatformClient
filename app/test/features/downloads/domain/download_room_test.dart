import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_room.dart';

import '../download_samples.dart';

final DownloadTrack _third = DownloadTrack(
  id: downloadIdOf('aaaaaaaaaaa'),
  title: 'One More Time',
  artists: const [],
);

Download _done(DownloadTrack track, {int minutes = 0, int? played}) => Download(
  track: track,
  status: DownloadStatus.done,
  requestedAt: requested.add(Duration(minutes: minutes)),
  playedAt: played == null ? null : requested.add(Duration(minutes: played)),
);

void main() {
  final lucky = getLucky.id;
  final life = giveLife.id;
  final sizes = {lucky: 40, life: 40, _third.id: 40};

  test('should remove nothing without a limit, or below it', () {
    final kept = [_done(getLucky), _done(giveLife)];
    final incoming = downloadOf(_third, minutes: 5);

    for (final limit in [null, 120]) {
      expect(
        evictionsFor(kept, sizes: sizes, limit: limit, incoming: incoming),
        isEmpty,
      );
    }
  });

  test('should make room with the least recently played', () {
    final kept = [_done(getLucky, played: 3), _done(giveLife, minutes: 1)];

    expect(
      evictionsFor(
        kept,
        sizes: sizes,
        limit: 100,
        incoming: downloadOf(_third, minutes: 5),
      ),
      {life},
    );
  });

  test('should never replace a track asked for at the same time', () {
    expect(
      evictionsFor(
        [_done(getLucky), _done(giveLife, minutes: 5)],
        sizes: sizes,
        limit: 60,
        incoming: downloadOf(_third, minutes: 5),
      ),
      isNull,
    );
  });

  test('should refuse a track larger than the limit', () {
    expect(
      evictionsFor(
        [_done(getLucky)],
        sizes: sizes,
        limit: 30,
        incoming: downloadOf(_third, minutes: 5),
      ),
      isNull,
    );
  });

  test('should not remove a track whose audio is missing', () {
    final kept = [_done(getLucky), _done(giveLife, minutes: 1)];

    expect(evictionsFor(kept, sizes: {life: 40}, limit: 0), {life});
  });

  test('should tell what a lower limit removes, oldest use first', () {
    final kept = [
      _done(getLucky, played: 9),
      _done(giveLife, minutes: 2),
      _done(_third, minutes: 1),
    ];

    expect(evictionsFor(kept, sizes: sizes, limit: 80), {_third.id});
    expect(evictionsFor(kept, sizes: sizes, limit: 40), {_third.id, life});
    expect(evictionsFor(kept, sizes: sizes, limit: 0), hasLength(3));
  });
}
