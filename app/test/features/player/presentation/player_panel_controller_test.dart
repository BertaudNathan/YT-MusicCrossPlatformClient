import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/infrastructure/drift_player_panel_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/memory_player_panel_store.dart';
import 'package:ytmusic_client/features/player/presentation/player_panel_controller.dart';

import '../../auth/presentation/space_switch_harness.dart';

void main() {
  group('playerPanelStoreProvider', () {
    test('should not use the last space while the next one opens', () async {
      final switching = SpaceSwitch();
      final container = ProviderContainer(overrides: switching.overrides);
      addTearDown(container.dispose);
      container.listen(playerPanelStoreProvider, (_, _) {});
      await pumpEventQueue();
      expect(
        container.read(playerPanelStoreProvider),
        isA<DriftPlayerPanelStore>(),
      );

      switching.switchAccount(container);
      await pumpEventQueue();

      expect(
        container.read(playerPanelStoreProvider),
        isA<MemoryPlayerPanelStore>(),
      );
    });
  });
}
