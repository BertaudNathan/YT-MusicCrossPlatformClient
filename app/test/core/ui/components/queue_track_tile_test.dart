import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';
import 'package:ytmusic_client/core/ui/components/queue_track_tile.dart';

import 'component_harness.dart';

Future<List<String>> _pump(
  WidgetTester tester, {
  bool first = false,
  bool last = false,
}) async {
  final calls = <String>[];
  await pumpComponent(
    tester,
    QueueTrackTile(
      title: 'Get Lucky',
      credits: const [
        [CreditLink('Daft Punk')],
      ],
      pageActions: [
        MenuAction(
          label: 'Go to album',
          icon: Icons.album,
          onSelected: () => calls.add('album'),
        ),
      ],
      artwork: null,
      onTap: () => calls.add('tap'),
      onMoveUp: first ? null : () => calls.add('up'),
      onMoveDown: last ? null : () => calls.add('down'),
      onRemove: () => calls.add('remove'),
    ),
  );
  return calls;
}

Future<void> _choose(WidgetTester tester, String action) async {
  await tester.tap(find.byTooltip('More actions for Get Lucky'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('should open the album from the menu', (tester) async {
    final calls = await _pump(tester);

    await _choose(tester, 'Go to album');

    expect(calls, ['album']);
  });

  testWidgets('should show the track', (tester) async {
    await _pump(tester);

    expect(find.text('Get Lucky'), findsOneWidget);
    expect(find.text('Daft Punk', findRichText: true), findsOneWidget);
  });

  testWidgets('should play the track when touched', (tester) async {
    final calls = await _pump(tester);

    await tester.tap(find.text('Get Lucky'));

    expect(calls, ['tap']);
  });

  testWidgets('should move and remove from its menu', (tester) async {
    final calls = await _pump(tester);

    await _choose(tester, 'Move up');
    await _choose(tester, 'Move down');
    await _choose(tester, 'Remove from queue');

    expect(calls, ['up', 'down', 'remove']);
  });

  testWidgets('should not offer a move beyond the ends', (tester) async {
    await _pump(tester, first: true, last: true);

    await tester.tap(find.byTooltip('More actions for Get Lucky'));
    await tester.pumpAndSettle();

    expect(find.text('Move up'), findsNothing);
    expect(find.text('Move down'), findsNothing);
    expect(find.text('Remove from queue'), findsOneWidget);
  });

  testWidgets('should offer the moves to screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    final calls = await _pump(tester);

    final node = tester.getSemantics(find.text('Get Lucky'));
    for (final label in ['Move up', 'Move down', 'Remove from queue']) {
      final action = CustomSemanticsAction(label: label);
      node.owner?.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(action),
      );
    }

    expect(calls, ['up', 'down', 'remove']);
    handle.dispose();
  });

  testWidgets('should meet the accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    await expectAccessibleComponent(tester);
    handle.dispose();
  });
}
