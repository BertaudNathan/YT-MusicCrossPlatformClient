import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/features/offline/presentation/pending_changes_bar.dart';

import 'pending_changes_harness.dart';

const _bar = Scaffold(body: Center(child: PendingChangesBar()));

void main() {
  testWidgets('should stay hidden while a change is simply being sent', (
    tester,
  ) async {
    final bar = PendingChangesHarness();
    await bar.add('Get Lucky');
    await bar.pump(tester, _bar);

    await bar.tell(tester, ConnectivityStatus.online);

    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('should count the changes waiting while offline', (tester) async {
    final bar = PendingChangesHarness();
    await bar.add('Get Lucky');
    await bar.add('Around the World');
    await bar.pump(tester, _bar);

    await bar.tell(tester, ConnectivityStatus.offline);

    expect(find.text('2 changes waiting to sync'), findsOneWidget);
  });

  testWidgets('should show outside of a page, above the mini player', (
    tester,
  ) async {
    final bar = PendingChangesHarness();
    await bar.add('Get Lucky');
    // Comme dans `PlayerShell` : aucun `Scaffold` autour.
    await bar.pump(tester, const Column(children: [PendingChangesBar()]));

    await bar.tell(tester, ConnectivityStatus.offline);

    expect(tester.takeException(), isNull);
    expect(find.text('1 change waiting to sync'), findsOneWidget);
  });

  testWidgets('should count the changes waiting after a failed try', (
    tester,
  ) async {
    final bar = PendingChangesHarness();
    final change = await bar.add('Get Lucky');
    await bar.outbox.postpone(change.id, until: DateTime.utc(2026, 12, 17));
    await bar.pump(tester, _bar);

    expect(find.text('1 change waiting to sync'), findsOneWidget);
  });

  testWidgets('should put the refused changes first', (tester) async {
    final bar = PendingChangesHarness();
    await bar.add('Get Lucky', failed: true);
    await bar.add('Around the World');
    await bar.pump(tester, _bar);

    await bar.tell(tester, ConnectivityStatus.offline);

    expect(find.text('1 change could not be synced'), findsOneWidget);
  });
}
