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
  VoidCallback? onFold,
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
            onFold: onFold,
            body: const SizedBox.expand(key: _body),
            panel: ListView(
              key: _panel,
              children: [
                TextButton(onPressed: () {}, child: const Text('Up next')),
                const SizedBox(height: 2000),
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

  testWidgets('should slide the panel over the body on a phone', (
    tester,
  ) async {
    await _pumpAt(tester, phone, open: true);
    await tester.pumpAndSettle();
    await _pumpAt(tester, phone, open: false);
    await tester.pump(const Duration(milliseconds: 50));

    // Le contenu a déjà toute sa place : le panneau le découvre en glissant.
    expect(tester.getSize(find.byKey(_body)).height, phone.height);
    expect(tester.getRect(find.byKey(_panel)).top, lessThan(phone.height));
    await tester.pumpAndSettle();
  });

  testWidgets('should fold when the list is pulled down from its top', (
    tester,
  ) async {
    var folds = 0;
    await _pumpAt(tester, phone, open: true, onFold: () => folds++);
    await tester.pumpAndSettle();

    await tester.drag(find.byKey(_panel), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(_panel), const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(folds, 0, reason: 'only scrolls back');

    await tester.drag(find.byKey(_panel), const Offset(0, 180));
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(_panel), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(folds, 1);
  });

  testWidgets('should not fold a panel beside the body by pulling it', (
    tester,
  ) async {
    var folds = 0;
    await _pumpAt(tester, desktop, open: true, onFold: () => folds++);
    await tester.pumpAndSettle();

    await tester.drag(find.byKey(_panel), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(folds, 0);
  });

  testWidgets('should put the panel beside the body on a phone held sideways', (
    tester,
  ) async {
    await _pumpAt(tester, const Size(780, 340), open: true);
    await tester.pumpAndSettle();

    final body = tester.getRect(find.byKey(_body));
    expect(body.height, 340);
    expect(
      tester.getRect(find.byKey(_panel)).left,
      greaterThanOrEqualTo(body.right),
    );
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
