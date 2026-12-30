import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'retrospective_harness.dart';
import 'stats_page_harness.dart';

/// Un écran bas, où rien ne tient sans défiler.
void _lowScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(600, 260)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

double _scrolled(WidgetTester tester) => tester
    .stateList<ScrollableState>(find.byType(Scrollable))
    .where((state) => state.position.axis == Axis.vertical)
    .last
    .position
    .pixels;

Future<void> _pageDown(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
  await tester.pumpAndSettle();
}

// WCAG 2.1.1 : sur ordinateur, Flutter ne relie pas seul la page au clavier.
void main() {
  final desktop = TargetPlatformVariant.desktop();

  testWidgets('should scroll the statistics with the keyboard', (tester) async {
    _lowScreen(tester);
    await StatsPageHarness(events: [heardOf(1), heardOf(2)]).pump(tester);
    await tester.pumpAndSettle();

    await _pageDown(tester);

    expect(_scrolled(tester), greaterThan(0));
  }, variant: desktop);

  testWidgets('should scroll the card shown with the keyboard', (tester) async {
    _lowScreen(tester);
    await RetrospectiveHarness(events: [heardOf(1), heardOf(2)]).pump(tester);
    await tester.pumpAndSettle();

    await _pageDown(tester);
    expect(_scrolled(tester), greaterThan(0));

    await nextCard(tester);
    expect(_scrolled(tester), 0);
    await _pageDown(tester);
    expect(_scrolled(tester), greaterThan(0));
  }, variant: desktop);
}
