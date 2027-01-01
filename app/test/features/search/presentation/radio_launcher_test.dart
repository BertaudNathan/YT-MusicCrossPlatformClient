import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/presentation/radio_launcher.dart';

import '../../player/presentation/player_harness.dart';
import '../application/catalog_page_fakes.dart';
import '../application/radio_fakes.dart';
import '../application/search_fakes.dart';

final class _Harness {
  new() {
    addTearDown(container.dispose);
    container.listen(playerControllerProvider, (_, _) {});
  }

  final radios = FakeRadios();
  final player = PlayerDoubles();
  late final container = ProviderContainer(
    overrides: [radiosProvider.overrideWithValue(radios), ...player.overrides],
  );

  Future<SearchFailure?> launch([CatalogId? seed]) => container
      .read(radioLauncherProvider)
      .launch(seed ?? idOf(CatalogKind.track, '5NV6Rdv1a3I'), 'fr');

  List<String>? get queue => container
      .read(playerControllerProvider)
      .queue
      ?.tracks
      .map((track) => track.title)
      .toList();
}

void main() {
  test('should play the radio from its first track', () async {
    final harness = _Harness();

    expect(await harness.launch(sampleArtistId), isNull);
    await pumpEventQueue();

    expect(harness.queue, ['Get Lucky', 'Lady']);
    expect(
      harness.container.read(playerControllerProvider).track?.title,
      'Get Lucky',
    );
    expect(harness.radios.asked, [(sampleArtistId, 'fr')]);
  });

  test('should tell a failure and leave the music alone', () async {
    final harness = _Harness();
    harness.radios.outcome = const Err(SearchFailure.offline);

    expect(await harness.launch(), SearchFailure.offline);

    expect(harness.queue, isNull);
  });

  test('should play only the last radio asked for', () async {
    final harness = _Harness();
    final first = Completer<void>();
    harness.radios.holds.add(first);
    final late = harness.launch();
    harness.radios.outcome = Success([sampleRadio.last]);
    await harness.launch(sampleArtistId);

    first.complete();

    expect(await late, isNull);
    await pumpEventQueue();
    expect(harness.queue, ['Lady']);
  });

  test('should drop a radio asked for by another session', () async {
    final harness = _Harness();
    final hold = Completer<void>();
    harness.radios.holds.add(hold);
    final late = harness.launch();
    harness.container.invalidate(playbackSessionProvider);

    hold.complete();
    await late;
    await pumpEventQueue();

    expect(harness.queue, isNull);
  });
}
