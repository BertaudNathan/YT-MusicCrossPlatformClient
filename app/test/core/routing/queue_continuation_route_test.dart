import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/search/presentation/radio_launcher.dart';

import '../../features/player/player_fakes.dart';
import '../../features/search/application/radio_fakes.dart';
import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

void main() {
  testWidgets('should follow the queue with a radio on any page', (
    tester,
  ) async {
    final radios = FakeRadios();
    final container = await pumpApp(
      tester,
      Authenticated(_account),
      overrides: [radiosProvider.overrideWithValue(radios)],
    );
    await openDeepLink(tester, container, AppRoutes.home);

    await container.read(playerControllerProvider.notifier).playAll([
      trackOf('one'),
    ], 0);
    await tester.pumpAndSettle();

    final queue = container.read(playerControllerProvider).queue!;
    expect(
      [for (final track in queue.tracks) track.title],
      ['one', 'Get Lucky', 'Lady'],
    );
    expect(radios.asked.single.$2, 'en');
  });
}
