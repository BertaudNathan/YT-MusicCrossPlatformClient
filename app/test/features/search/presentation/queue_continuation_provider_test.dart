import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/presentation/queue_continuation_provider.dart';
import 'package:ytmusic_client/features/search/presentation/radio_launcher.dart';
import 'package:ytmusic_client/features/settings/presentation/continue_with_radio_controller.dart';

import '../../player/player_fakes.dart';
import '../../player/presentation/player_harness.dart';
import '../application/radio_fakes.dart';

Future<ProviderContainer> _play(FakeRadios radios, {bool on = true}) async {
  final container = ProviderContainer(
    overrides: [
      radiosProvider.overrideWithValue(radios),
      initialContinueWithRadioProvider.overrideWithValue(on),
      ...PlayerDoubles().overrides,
    ],
  );
  addTearDown(container.dispose);
  container
    ..listen(playerControllerProvider, (_, _) {})
    ..listen(queueContinuationProvider('fr'), (_, _) {});
  await container.read(playerControllerProvider.notifier).playAll([
    trackOf('one'),
  ], 0);
  await pumpEventQueue();
  return container;
}

List<String> _titles(ProviderContainer container) => [
  for (final track in container.read(playerControllerProvider).queue!.tracks)
    track.title,
];

void main() {
  test('should follow the queue with the radio of its last track', () async {
    final radios = FakeRadios();

    final container = await _play(radios);

    expect(_titles(container), ['one', 'Get Lucky', 'Lady']);
    final [(seed, language)] = radios.asked;
    expect(seed.value, trackOf('one').id.value);
    expect(language, 'fr');
  });

  test('should leave the queue alone without a connection', () async {
    final radios = FakeRadios()..outcome = const Err(SearchFailure.offline);

    expect(_titles(await _play(radios)), ['one']);
  });

  test('should follow the setting', () async {
    final radios = FakeRadios();

    expect(_titles(await _play(radios, on: false)), ['one']);
    expect(radios.asked, isEmpty);
  });
}
