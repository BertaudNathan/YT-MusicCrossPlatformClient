import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';

import '../application/catalog_page_fakes.dart';
import '../application/search_fakes.dart';
import 'catalog_page_harness.dart';

const _start = 'Start radio';
final String _artist = AppRoutes.artistOf(sampleArtistId.value);

/// Pictogramme seul ou avec son texte, selon la largeur de l'écran.
final Finder _button = find.ancestor(
  of: find.byIcon(Icons.radio),
  matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
);

void main() {
  Future<CatalogPageHarness> open(WidgetTester tester) async {
    final harness = CatalogPageHarness();
    await harness.pump(tester, _artist);
    return harness;
  }

  testWidgets('should start the radio of an artist', (tester) async {
    final harness = await open(tester);

    await tester.tap(_button);
    await tester.pumpAndSettle();

    expect(harness.radios.asked, [(sampleArtistId, 'en')]);
    expect(harness.playerOf(tester).track?.title, 'Get Lucky');
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('should start the radio of a track from its menu', (
    tester,
  ) async {
    final harness = await open(tester);

    await tester.tap(find.byTooltip('More actions for Instant Crush'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PopupMenuItem<int>, _start));
    await tester.pumpAndSettle();

    expect(harness.radios.asked, [
      (idOf(CatalogKind.track, 'khnokW3Mw24'), 'en'),
    ]);
    expect(harness.playerOf(tester).queue?.tracks, hasLength(2));
  });

  testWidgets('should say that the radio is coming', (tester) async {
    final harness = await open(tester);
    final hold = Completer<void>();
    harness.radios.holds.add(hold);

    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.text('Starting a radio from Daft Punk…'), findsOneWidget);

    hold.complete();
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final (failure, message) in [
    (
      SearchFailure.offline,
      "You're offline. Starting a radio needs a connection.",
    ),
    (SearchFailure.notFound, 'There is no radio for Daft Punk.'),
    (
      SearchFailure.unavailable,
      "YouTube Music isn't responding. Try again in a moment.",
    ),
    (
      SearchFailure.signedOut,
      'Your session has ended. Sign in again to start a radio.',
    ),
    (SearchFailure.unexpected, "The radio couldn't start. Try again."),
  ]) {
    testWidgets('should explain ${failure.code}', (tester) async {
      final harness = await open(tester);
      harness.radios.outcome = Err(failure);

      await tester.tap(_button);
      await tester.pumpAndSettle();

      expect(find.text(message), findsOneWidget);
      expect(harness.playerOf(tester).track, isNull);
    });
  }

  testWidgets('should fit a small phone with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final semantics = tester.ensureSemantics();

    await open(tester);

    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    testWidgets('should keep its contrast in ${theme.brightness.name}', (
      tester,
    ) async {
      final harness = CatalogPageHarness();
      await harness.pump(tester, _artist, theme: theme);

      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }
}
