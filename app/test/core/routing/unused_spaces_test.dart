import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/other_spaces_providers.dart';

import '../../features/auth/application/auth_fakes.dart';
import 'router_harness.dart';

void main() {
  for (final (state, started) in [
    (Authenticated(testAccount), true),
    (const Unauthenticated(), false),
  ]) {
    testWidgets('should ${started ? '' : 'not '}look for unused spaces when '
        '${state.runtimeType}', (tester) async {
      var looked = false;
      await pumpApp(
        tester,
        state,
        overrides: [
          unusedSpacesPurgeProvider.overrideWith((ref) => looked = true),
        ],
      );
      await tester.pumpAndSettle();

      expect(looked, started);
    });
  }
}
