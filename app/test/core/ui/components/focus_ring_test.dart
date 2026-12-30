import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/focus_ring.dart';

import 'component_harness.dart';

Rect? _ring(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find
        .descendant(
          of: find.byType(FocusRing),
          matching: find.byType(CustomPaint),
        )
        .first,
  );
  return (paint.foregroundPainter as FocusRingPainter?)?.target;
}

Future<void> _tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
}

Rect _around(WidgetTester tester, Finder finder) =>
    tester.getRect(find.descendant(of: finder, matching: find.byType(InkWell)));

void main() {
  group('FocusRing', () {
    for (final variant in AppButtonVariant.values) {
      testWidgets('should surround a ${variant.name} button', (tester) async {
        await pumpComponent(
          tester,
          FocusRing(
            child: Center(
              child: AppButton(label: 'A', onPressed: () {}, variant: variant),
            ),
          ),
        );
        expect(_ring(tester), isNull);

        await _tab(tester);

        final button = _around(tester, find.byType(AppButton));
        final origin = tester.getTopLeft(find.byType(FocusRing));
        expect(_ring(tester), button.shift(-origin));
      });
    }

    testWidgets('should go away once the pointer is used', (tester) async {
      await pumpComponent(
        tester,
        FocusRing(
          child: AppButton(label: 'A', onPressed: () {}),
        ),
      );
      await _tab(tester);
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();

      expect(_ring(tester), isNull);
    });

    testWidgets('should leave a text field its own mark', (tester) async {
      await pumpComponent(tester, const FocusRing(child: TextField()));
      await _tab(tester);

      expect(_ring(tester), isNull);
    });

    testWidgets('should follow the focus into a scrolled list', (tester) async {
      await pumpComponent(
        tester,
        SizedBox(
          height: 200,
          child: FocusRing(
            child: ListView(
              children: [
                for (var i = 0; i < 9; i++)
                  ListTile(title: Text('$i'), onTap: () {}),
              ],
            ),
          ),
        ),
      );
      for (var i = 0; i < 7; i++) {
        await _tab(tester);
      }

      final origin = tester.getTopLeft(find.byType(FocusRing));
      final tile = tester.getRect(find.widgetWithText(ListTile, '6'));
      expect(_ring(tester), tile.shift(-origin));
    });
  });
}
