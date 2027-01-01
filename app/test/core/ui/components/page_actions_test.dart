import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/page_actions.dart';
import 'package:ytmusic_client/core/ui/components/split_page.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';

import 'component_harness.dart';

Widget _action(String label, {AppButtonVariant? variant}) =>
    AdaptiveActionButton(
      icon: Icons.add,
      label: label,
      onPressed: () {},
      variant: variant ?? AppButtonVariant.tonal,
    );

Future<void> _pump(
  WidgetTester tester, {
  double width = 1200,
  double textScale = 1,
  ThemeData? theme,
}) {
  tester.view
    ..physicalSize = Size(width, 800)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  return pumpComponent(
    tester,
    SplitPage(
      header: PageActions(
        primary: _action('Play', variant: AppButtonVariant.primary),
        actions: [
          for (final label in ['Shuffle', 'Download', 'Sort', 'Edit'])
            _action(label),
          _action('Delete', variant: AppButtonVariant.danger),
        ],
      ),
      list: (header) => ListView(children: [?header]),
    ),
    theme: theme,
  );
}

const _labels = ['Shuffle', 'Download', 'Play', 'Sort', 'Edit', 'Delete'];

void main() {
  testWidgets('should line up round buttons without words on a wide screen', (
    tester,
  ) async {
    await _pump(tester);

    final centers = [
      for (final label in _labels) tester.getCenter(find.byTooltip(label)),
    ];
    for (final (i, label) in _labels.indexed) {
      expect(find.text(label), findsNothing);
      expect(centers[i].dy, centers.first.dy, reason: 'one row');
      if (i > 0) expect(centers[i].dx, greaterThan(centers[i - 1].dx));
    }
  });

  testWidgets('should make the main action stand out', (tester) async {
    await _pump(tester);

    final play = tester.getSize(find.byTooltip('Play'));
    expect(play.width, play.height);
    expect(
      play.width,
      greaterThan(tester.getSize(find.byTooltip('Edit')).width),
    );
  });

  testWidgets('should keep words, main action first, in one column', (
    tester,
  ) async {
    await _pump(tester, width: 800);

    expect(find.text('Play'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Play')).dx,
      lessThan(tester.getCenter(find.text('Shuffle')).dx),
    );
  });

  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    testWidgets('should be accessible (${theme.brightness.name})', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, textScale: 2, theme: theme);

      await expectAccessibleComponent(tester);
      expect(tester.takeException(), isNull);
      // La corbeille, sans texte : au moins 3:1 sur son fond.
      final colors = theme.colorScheme;
      double light(Color color) => color.computeLuminance() + 0.05;
      final ratio =
          light(colors.errorContainer) / light(colors.surfaceContainer);
      expect(ratio > 1 ? ratio : 1 / ratio, greaterThanOrEqualTo(3));
      handle.dispose();
    });
  }
}
