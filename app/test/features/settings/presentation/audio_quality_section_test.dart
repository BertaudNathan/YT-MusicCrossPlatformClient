import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/settings/presentation/audio_quality_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/audio_quality_section.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../settings_fakes.dart';

final class _Section {
  final store = FakeSettingsStore();
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester, {ThemeData? theme}) async {
    container = ProviderContainer(
      overrides: [
        settingsStoreProvider.overrideWithValue(store),
        networkKindProvider.overrideWith((ref) => const Stream.empty()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: theme ?? AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(children: const [AudioQualitySection()]),
          ),
        ),
      ),
    );
  }

  AudioQualityChoices get choices =>
      container.read(audioQualityChoicesProvider);
}

/// Option [label] du groupe [group] (« On Wi-Fi » ou « On mobile data »).
Finder _option(String group, String label) => find.descendant(
  of: find.ancestor(
    of: find.text(group),
    matching: find.byKey(ValueKey('audio-quality-$group')),
  ),
  matching: find.text(label),
);

void main() {
  testWidgets('should show the quality chosen for each network', (
    tester,
  ) async {
    await _Section().pump(tester);

    expect(find.text('Audio quality'), findsOneWidget);
    expect(
      tester.getSemantics(_option('On Wi-Fi', 'High')),
      isSemantics(isChecked: true),
    );
    expect(
      tester.getSemantics(_option('On mobile data', 'Normal')),
      isSemantics(isChecked: true),
    );
  });

  testWidgets('should save the quality chosen on mobile data', (tester) async {
    final section = _Section();
    await section.pump(tester);

    await tester.tap(_option('On mobile data', 'Low (saves data)'));
    await tester.pumpAndSettle();

    expect(section.choices.mobile, AudioQuality.low);
    expect(section.store.savedAudioQuality.mobile, AudioQuality.low);
  });

  testWidgets('should save the quality chosen on Wi-Fi', (tester) async {
    final section = _Section();
    await section.pump(tester);

    await tester.tap(_option('On Wi-Fi', 'Normal'));
    await tester.pumpAndSettle();

    expect(section.choices.unmetered, AudioQuality.normal);
  });

  testWidgets('should announce each network as a heading', (tester) async {
    await _Section().pump(tester);

    for (final title in ['Audio quality', 'On Wi-Fi', 'On mobile data']) {
      expect(
        tester.getSemantics(find.text(title)),
        isSemantics(isHeader: true),
      );
    }
  });

  testWidgets('should meet the accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      await _Section().pump(tester, theme: theme);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
    handle.dispose();
  });
}
