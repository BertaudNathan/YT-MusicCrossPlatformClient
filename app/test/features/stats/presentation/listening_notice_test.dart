import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_notice.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../stats_fakes.dart';
import 'listening_widgets_harness.dart';

Widget _gate({VoidCallback? onOpenPolicy}) => ListeningNoticeGate(
  onOpenPolicy: onOpenPolicy ?? () {},
  child: const Scaffold(body: Text('Library')),
);

const _record = 'Record my history';
const _refuse = "Don't record";

void main() {
  _answerTests();
  _displayTests();
}

void _answerTests() {
  testWidgets('should inform before anything else', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore());
    await l.pump(tester, _gate());

    expect(find.text('Library'), findsNothing);
    await tapVisible(tester, _record);
    await tester.pumpAndSettle();

    expect(find.text('Library'), findsOneWidget);
    expect(find.text(_record), findsNothing);
    expect(l.consent?.allowed, isTrue);
    expect(await l.kept(), 1);
  });

  testWidgets('should keep nothing once refused', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore());
    await l.pump(tester, _gate());

    await tapVisible(tester, _refuse);
    await tester.pumpAndSettle();

    expect(find.text('Library'), findsOneWidget);
    expect(l.state, ListeningConsent.refused);
    expect(await l.kept(), 0);
  });

  testWidgets('should tell when the answer is not saved', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore());
    await l.pump(tester, _gate());
    l.consent?.broken = true;

    await tapVisible(tester, _record);
    await tester.pumpAndSettle();

    expect(find.text('Library'), findsOneWidget);
    expect(find.textContaining("couldn't be saved"), findsOneWidget);
  });

  testWidgets('should tell when a refusal partly failed', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore());
    await l.pump(tester, _gate());
    l.consent?.broken = true;

    await tapVisible(tester, _refuse);
    await tester.pumpAndSettle();

    expect(l.state, ListeningConsent.refused);
    expect(find.textContaining('Try again in the settings'), findsOneWidget);
  });

  testWidgets('should open the privacy policy', (tester) async {
    var opened = 0;
    await ListeningWidget(FakeListeningConsentStore())
        .pump(tester, _gate(onOpenPolicy: () => opened++));

    await tapVisible(tester, 'Privacy policy');

    expect(opened, 1);
  });
}

void _displayTests() {
  for (final (name, consent) in [
    ('allowed', FakeListeningConsentStore(true)),
    ('refused', FakeListeningConsentStore(false)),
    ('nothing to record', null),
  ]) {
    testWidgets('should not show again: $name', (tester) async {
      await ListeningWidget(consent).pump(tester, _gate());

      expect(find.text(_record), findsNothing);
      expect(find.text('Library'), findsOneWidget);
    });
  }

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should be accessible in $name', (tester) async {
      await ListeningWidget(FakeListeningConsentStore())
          .pump(tester, _gate(), theme: theme);

      await expectAccessible(tester);
    });
  }

  testWidgets('should fit a small screen with large text in French', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await ListeningWidget(FakeListeningConsentStore())
        .pump(tester, _gate(), locale: const Locale('fr'));

    expect(tester.takeException(), isNull);
    await tapVisible(tester, 'Ne pas enregistrer');
    await tester.pumpAndSettle();
    expect(find.text('Library'), findsOneWidget);
  });
}
