import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

import 'component_harness.dart';

Future<List<String>> _pump(WidgetTester tester) async {
  final chosen = <String>[];
  await pumpComponent(
    tester,
    ActionsMenuButton(
      label: 'More actions for Get Lucky',
      actions: [
        MenuAction(
          label: 'Play next',
          icon: Icons.playlist_play,
          onSelected: () => chosen.add('next'),
        ),
        MenuAction(
          label: 'Add to queue',
          icon: Icons.queue_music,
          onSelected: () => chosen.add('add'),
        ),
      ],
    ),
  );
  return chosen;
}

void main() {
  testWidgets('should run the chosen action', (tester) async {
    final chosen = await _pump(tester);

    await tester.tap(find.byTooltip('More actions for Get Lucky'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to queue'));
    await tester.pumpAndSettle();

    expect(chosen, ['add']);
  });

  testWidgets('should list every action', (tester) async {
    await _pump(tester);

    await tester.tap(find.byTooltip('More actions for Get Lucky'));
    await tester.pumpAndSettle();

    expect(find.text('Play next'), findsOneWidget);
    expect(find.text('Add to queue'), findsOneWidget);
  });

  testWidgets('should be reachable with the keyboard', (tester) async {
    final chosen = await _pump(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(chosen, ['next']);
  });

  testWidgets('should be large enough and labelled', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    final size = tester.getSize(find.byType(ActionsMenuButton));
    expect(size.height, greaterThanOrEqualTo(AppSizes.minTapTarget));
    await expectAccessibleComponent(tester);
    handle.dispose();
  });

  testWidgets('should keep its menu accessible', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    await tester.tap(find.byTooltip('More actions for Get Lucky'));
    await tester.pumpAndSettle();

    await expectAccessibleComponent(tester);
    handle.dispose();
  });
}
