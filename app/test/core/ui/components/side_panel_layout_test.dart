import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/side_panel_layout.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';

import 'component_harness.dart';

const _body = Key('body');
const _panel = Key('panel');

Future<void> _pumpAt(
  WidgetTester tester,
  Size size, {
  required bool open,
  bool reduceMotion = false,
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(size: size, disableAnimations: reduceMotion),
        child: Scaffold(
          body: SidePanelLayout(
            open: open,
            body: const SizedBox.expand(key: _body),
            panel: ListView(
              key: _panel,
              children: [
                TextButton(onPressed: () {}, child: const Text('Up next')),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  const desktop = Size(1400, 900);
  const phone = Size(390, 800);

  testWidgets('should put the open panel beside the body on a wide screen', (
    tester,
  ) async {
    await _pumpAt(tester, desktop, open: true);
    await tester.pumpAndSettle();

    final body = tester.getRect(find.byKey(_body));
    final panel = tester.getRect(find.byKey(_panel));
    expect(panel.left, greaterThanOrEqualTo(body.right));
    expect(panel.right, desktop.width);
  });

  testWidgets('should give the body the whole width when closed', (
    tester,
  ) async {
    await _pumpAt(tester, desktop, open: false);
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byKey(_body)).width, desktop.width);
  });

  testWidgets('should put the open panel below the body on a phone', (
    tester,
  ) async {
    await _pumpAt(tester, phone, open: true);
    await tester.pumpAndSettle();

    final body = tester.getRect(find.byKey(_body));
    final panel = tester.getRect(find.byKey(_panel));
    expect(body.width, phone.width);
    expect(panel.width, phone.width);
    expect(panel.top, greaterThanOrEqualTo(body.bottom));
    expect(panel.bottom, phone.height);
    expect(body.height, greaterThan(0));
  });

  testWidgets('should give the body the whole height when closed on a phone', (
    tester,
  ) async {
    await _pumpAt(tester, phone, open: false);
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byKey(_body)).height, phone.height);
  });

  testWidgets('should unfold from the bottom on a phone', (tester) async {
    await _pumpAt(tester, phone, open: false);
    await tester.pumpAndSettle();
    await _pumpAt(tester, phone, open: true);
    await tester.pump(const Duration(milliseconds: 50));

    final halfway = tester.getRect(find.byKey(_panel));
    await tester.pumpAndSettle();
    final unfolded = tester.getRect(find.byKey(_panel));
    expect(halfway.top, greaterThan(unfolded.top));
  });

  testWidgets('should hide a closed panel from touch, keyboard and readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpAt(tester, phone, open: false);
    await tester.pumpAndSettle();

    expect(find.text('Up next').hitTestable(), findsNothing);
    expect(find.bySemanticsLabel('Up next'), findsNothing);
    final focus = Focus.of(tester.element(find.text('Up next')));
    expect(focus.canRequestFocus && !focus.descendantsAreFocusable, isFalse);
    handle.dispose();
  });

  testWidgets('should not animate when motion is reduced', (tester) async {
    await _pumpAt(tester, phone, open: false, reduceMotion: true);
    await _pumpAt(tester, phone, open: true, reduceMotion: true);
    await tester.pump();

    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Up next').hitTestable(), findsOneWidget);
  });

  testWidgets('should meet accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpAt(tester, desktop, open: true);
    await tester.pumpAndSettle();

    await expectAccessibleComponent(tester);
    handle.dispose();
  });
}
