import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/swipe_area.dart';

import 'component_harness.dart';

const _box = Key('box');

SwipeArea _area(
  List<String> calls, {
  bool horizontal = true,
  bool vertical = true,
}) => SwipeArea(
  onSwipeNext: horizontal ? () => calls.add('next') : null,
  onSwipePrevious: horizontal ? () => calls.add('previous') : null,
  onSwipeUp: vertical ? () => calls.add('up') : null,
  onSwipeDown: vertical ? () => calls.add('down') : null,
  // Un fond, pour que la zone reçoive les touchers comme une pochette.
  child: const ColoredBox(
    key: _box,
    color: Colors.transparent,
    child: SizedBox(width: 300, height: 300),
  ),
);

Future<void> _pump(
  WidgetTester tester,
  Widget area, {
  TextDirection direction = TextDirection.ltr,
}) => pumpComponent(
  tester,
  Directionality(textDirection: direction, child: area),
);

void main() {
  final box = find.byKey(_box);

  testWidgets('should go to the next track when swiped to the left', (
    tester,
  ) async {
    final calls = <String>[];
    await _pump(tester, _area(calls));

    await tester.fling(box, const Offset(-200, 0), 1000);

    expect(calls, ['next']);
  });

  testWidgets('should go to the previous track when swiped to the right', (
    tester,
  ) async {
    final calls = <String>[];
    await _pump(tester, _area(calls));

    await tester.fling(box, const Offset(200, 0), 1000);

    expect(calls, ['previous']);
  });

  testWidgets('should reverse the sides when written right to left', (
    tester,
  ) async {
    final calls = <String>[];
    await _pump(tester, _area(calls), direction: TextDirection.rtl);

    await tester.fling(box, const Offset(-200, 0), 1000);
    await tester.pump();
    await tester.fling(box, const Offset(200, 0), 1000);

    expect(calls, ['previous', 'next']);
  });

  testWidgets('should report swipes up and down', (tester) async {
    final calls = <String>[];
    await _pump(tester, _area(calls));

    await tester.fling(box, const Offset(0, -200), 1000);
    await tester.fling(box, const Offset(0, 200), 1000);

    expect(calls, ['up', 'down']);
  });

  testWidgets('should ignore a short and slow drag', (tester) async {
    final calls = <String>[];
    await _pump(tester, _area(calls));

    await tester.timedDrag(
      box,
      const Offset(-40, 0),
      const Duration(seconds: 1),
    );

    expect(calls, isEmpty);
  });

  testWidgets('should take a long and slow drag', (tester) async {
    final calls = <String>[];
    await _pump(tester, _area(calls));

    await tester.timedDrag(
      box,
      const Offset(-100, 0),
      const Duration(seconds: 2),
    );

    expect(calls, ['next']);
  });

  testWidgets('should take a short and quick flick', (tester) async {
    final calls = <String>[];
    await _pump(tester, _area(calls));

    await tester.fling(box, const Offset(-50, 0), 600);

    expect(calls, ['next']);
  });

  testWidgets('should ignore the mouse', (tester) async {
    final calls = <String>[];
    await _pump(tester, _area(calls));

    await tester.drag(
      box,
      const Offset(-200, 0),
      kind: PointerDeviceKind.mouse,
    );

    expect(calls, isEmpty);
  });

  testWidgets('should follow the finger sideways, then come back', (
    tester,
  ) async {
    await _pump(tester, _area([]));
    final start = tester.getTopLeft(box);

    final gesture = await tester.startGesture(tester.getCenter(box));
    await gesture.moveBy(const Offset(-30, 0));
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    final moved = tester.getTopLeft(box);
    await gesture.up();
    await tester.pump();

    expect(moved.dx, lessThan(start.dx));
    expect(moved.dy, start.dy);
    expect(tester.getTopLeft(box), start);
  });

  testWidgets('should leave sideways drags to its parent without sides', (
    tester,
  ) async {
    final calls = <String>[];
    var parent = 0;
    await _pump(
      tester,
      GestureDetector(
        onHorizontalDragEnd: (_) => parent++,
        child: _area(calls, horizontal: false),
      ),
    );

    await tester.fling(box, const Offset(-200, 0), 1000);

    expect(calls, isEmpty);
    expect(parent, 1);
  });

  testWidgets('should not offer the gestures to screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _area([]));

    final data = tester.getSemantics(box).getSemanticsData();

    expect(data.hasAction(SemanticsAction.scrollLeft), isFalse);
    expect(data.hasAction(SemanticsAction.scrollUp), isFalse);
    handle.dispose();
  });
}
