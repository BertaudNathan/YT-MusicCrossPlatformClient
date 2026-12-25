import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'playlist_editor_steps.dart';

/// Prend la poignée [index] et la tire de [distance], sans lâcher.
Future<TestGesture> _hold(
  WidgetTester tester,
  int index,
  double distance,
) async {
  final handle = find.byIcon(Icons.drag_handle).at(index);
  final gesture = await tester.startGesture(tester.getCenter(handle));
  await tester.pump();
  for (var step = 0; step < 10; step++) {
    await gesture.moveBy(Offset(0, distance / 10));
    await tester.pump(const Duration(milliseconds: 50));
  }
  return gesture;
}

void main() {
  testWidgets('should drag the whole selection under the finger', (
    tester,
  ) async {
    await openEditor(tester);
    await pick(tester, lucky);
    await pick(tester, give);
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    final before = (top(lucky.title), top(give.title));

    final gesture = await _hold(tester, 0, 200);

    // Chaque titre n'est montré qu'une fois : sous le doigt, pas à sa place.
    expect(find.text(give.title), findsOneWidget);
    expect(top(lucky.title), closeTo(before.$1 + 200, 1));
    expect(top(give.title), closeTo(before.$2 + 200, 8));
    expect(
      find.descendant(of: find.byType(Badge), matching: find.text('2')),
      findsOneWidget,
    );

    await gesture.up();
    await tester.pumpAndSettle();
    expect(orderOf(tester), [added.title, lucky.title, give.title]);
    expect(find.byType(Badge), findsNothing);
  });

  testWidgets('should show the rows above the one held', (tester) async {
    await openEditor(tester);
    await pick(tester, lucky);
    await pick(tester, added);

    final gesture = await _hold(tester, 2, 100);

    expect(
      tester.getTopLeft(find.text(lucky.title)).dy,
      lessThan(tester.getTopLeft(find.text(added.title)).dy),
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(orderOf(tester), [give.title, lucky.title, added.title]);
  });

  testWidgets('should gather the selection dropped where it was held', (
    tester,
  ) async {
    await openEditor(tester);
    await pick(tester, lucky);
    await pick(tester, added);

    final gesture = await _hold(tester, 0, 24);
    await gesture.moveBy(const Offset(0, -24));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(orderOf(tester), [lucky.title, added.title, give.title]);
  });

  testWidgets('should change nothing when a handle is only pressed', (
    tester,
  ) async {
    await openEditor(tester);
    await pick(tester, lucky);
    await pick(tester, added);

    await tester.tap(find.byIcon(Icons.drag_handle).first);
    await tester.pumpAndSettle();

    expect(orderOf(tester), [lucky.title, give.title, added.title]);
  });

  testWidgets('should drag a row that is not selected on its own', (
    tester,
  ) async {
    await openEditor(tester);
    await pick(tester, give);
    await pick(tester, added);
    final before = tester.getTopLeft(find.text(added.title)).dy;

    final gesture = await _hold(tester, 0, 10);

    expect(find.byType(Badge), findsNothing);
    expect(tester.getTopLeft(find.text(added.title)).dy, before);
    await gesture.up();
    await tester.pumpAndSettle();
  });
}
