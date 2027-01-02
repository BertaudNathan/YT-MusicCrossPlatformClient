import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/settings/domain/app_locale.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';
import 'package:ytmusic_client/features/settings/presentation/audio_quality_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/audio_quality_section.dart';
import 'package:ytmusic_client/features/settings/presentation/continue_with_radio_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/settings_page.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../settings_fakes.dart';

final class _Page {
  final store = FakeSettingsStore();
  late ProviderContainer container;
  int statsOpened = 0;

  Future<void> pump(
    WidgetTester tester, {
    DisplaySettings initial = const DisplaySettings(),
  }) async {
    container = ProviderContainer(
      overrides: [
        settingsStoreProvider.overrideWithValue(store),
        initialDisplaySettingsProvider.overrideWithValue(initial),
        networkKindProvider.overrideWith((ref) => const Stream.empty()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsPage(
            onOpenStats: () => statsOpened++,
            onOpenHistory: () {},
          ),
        ),
      ),
    );
  }

  DisplaySettings get settings => container.read(displaySettingsProvider);
}

void _expectChosen(
  WidgetTester tester,
  String option, {
  required bool chosen,
}) => expect(
  tester.getSemantics(find.text(option)),
  isSemantics(isChecked: chosen),
);

void main() {
  testWidgets('should end with a button to the statistics', (tester) async {
    final page = _Page();
    await page.pump(tester);
    final button = find.text('See the statistics');

    await tester.scrollUntilVisible(button, 300);
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.tap(button);

    expect(page.statsOpened, 1);
    final list = tester.getRect(find.byType(ListView));
    expect(list.bottom - tester.getRect(button).bottom, lessThan(64));
  });

  testWidgets('should offer the audio quality of each network', (tester) async {
    await _Page().pump(tester);

    await tester.scrollUntilVisible(find.byType(AudioQualitySection), 200);

    expect(find.byType(AudioQualitySection), findsOneWidget);
  });

  testWidgets('should turn the radio after the queue off', (tester) async {
    final page = _Page();
    await page.pump(tester);
    final title = find.text('Keep playing with a radio');
    await tester.scrollUntilVisible(title, 200);

    await tester.tap(title);
    await tester.pumpAndSettle();

    expect(page.container.read(continueWithRadioProvider), isFalse);
    expect(page.store.savedContinueWithRadio, isFalse);
    expect(tester.getSemantics(title), isSemantics(isToggled: false));
  });

  testWidgets('should list each language in its own language', (tester) async {
    await _Page().pump(tester);

    expect(find.text('System language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);
  });

  testWidgets('should follow the system language by default', (tester) async {
    final handle = tester.ensureSemantics();
    await _Page().pump(tester);

    _expectChosen(tester, 'System language', chosen: true);
    _expectChosen(tester, 'Français', chosen: false);
    handle.dispose();
  });

  testWidgets('should choose a language', (tester) async {
    final page = _Page();
    await page.pump(tester);

    await tester.tap(find.text('Français'));
    await tester.pump();

    expect(page.settings.language, const AppLocale.of('fr'));
    expect(page.store.saved.language, const AppLocale.of('fr'));
  });

  testWidgets('should go back to the system language', (tester) async {
    final page = _Page();
    await page.pump(
      tester,
      initial: const DisplaySettings(language: AppLocale.of('fr')),
    );

    await tester.tap(find.text('System language'));
    await tester.pump();

    expect(page.settings.language, isNull);
  });

  testWidgets('should choose a theme', (tester) async {
    final page = _Page();
    await page.pump(tester);

    await tester.scrollUntilVisible(find.text('High contrast'), 100);
    await tester.tap(find.text('High contrast'));
    await tester.pump();

    expect(page.settings.theme, ThemeChoice.highContrast);
  });

  testWidgets('should reduce animations', (tester) async {
    final page = _Page();
    await page.pump(tester);

    await tester.scrollUntilVisible(find.text('Reduce animations'), 100);
    await tester.tap(find.text('Reduce animations'));
    await tester.pump();

    expect(page.settings.reduceMotion, isTrue);
  });

  testWidgets('should meet accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await _Page().pump(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('should stay usable at twice the text size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _Page().pump(tester);

    await tester.scrollUntilVisible(find.text('Reduce animations'), 100);

    expect(tester.takeException(), isNull);
  });
}
