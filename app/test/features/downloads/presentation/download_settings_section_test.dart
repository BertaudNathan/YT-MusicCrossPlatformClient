import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/download_settings.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/download_platform.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_settings_section.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/download_settings_controller.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../../settings/settings_fakes.dart';
import 'download_doubles.dart';

final class _Section {
  new({DownloadPlatform? platform})
    : platform = platform ?? FakeDownloadPlatform();

  final DownloadPlatform platform;
  final store = FakeSettingsStore();
  late ProviderContainer container;

  Future<void> pump(
    WidgetTester tester, {
    ThemeData? theme,
    Locale locale = const Locale('en'),
  }) async {
    container = ProviderContainer(
      overrides: [
        settingsStoreProvider.overrideWithValue(store),
        downloadStoreProvider.overrideWithValue(null),
        downloadManagerProvider.overrideWith((ref) => null),
        downloadPlatformProvider.overrideWithValue(platform),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(children: const [DownloadSettingsSection()]),
          ),
        ),
      ),
    );
  }

  DownloadSettings get settings => container.read(downloadSettingsProvider);
}

void main() {
  testWidgets('should download on Wi-Fi only until told otherwise', (
    tester,
  ) async {
    final section = _Section();
    await section.pump(tester);

    final wifi = find.widgetWithText(SwitchListTile, 'Download on Wi-Fi only');
    expect(tester.widget<SwitchListTile>(wifi).value, isTrue);
    await tester.tap(wifi);
    await tester.pump();

    expect(section.settings.wifiOnly, isFalse);
    expect(section.store.savedDownloads.wifiOnly, isFalse);
  });

  testWidgets('should choose the quality of the next downloads', (
    tester,
  ) async {
    final section = _Section();
    await section.pump(tester);

    expect(find.text('Download quality'), findsOneWidget);
    await tester.tap(find.text('Low (saves data)'));
    await tester.pump();

    expect(section.settings.quality, AudioQuality.low);
  });

  testWidgets('should download the lyrics until told otherwise', (
    tester,
  ) async {
    final section = _Section();
    await section.pump(tester);

    final lyrics = find.widgetWithText(
      SwitchListTile,
      'Download lyrics with songs',
    );
    expect(tester.widget<SwitchListTile>(lyrics).value, isTrue);
    await tester.tap(lyrics);
    await tester.pump();

    expect(section.settings.lyrics, isFalse);
    expect(section.store.savedDownloads.lyrics, isFalse);
  });

  testWidgets('should not offer Wi-Fi only where the system cannot wait', (
    tester,
  ) async {
    await _Section(platform: FakeDownloadPlatform()..waitsForWifi = false)
        .pump(tester);

    expect(find.text('Download on Wi-Fi only'), findsNothing);
    expect(find.text('Download quality'), findsOneWidget);
  });

  testWidgets('should hide itself where nothing can be downloaded', (
    tester,
  ) async {
    await _Section(platform: const NoDownloads()).pump(tester);

    expect(find.text('Downloads'), findsNothing);
  });

  testWidgets('should speak French', (tester) async {
    await _Section().pump(tester, locale: const Locale('fr'));

    expect(find.text('Télécharger en Wi-Fi uniquement'), findsOneWidget);
    expect(find.text('Qualité des téléchargements'), findsOneWidget);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should be accessible in $name theme', (tester) async {
      final handle = tester.ensureSemantics();
      await _Section().pump(tester, theme: theme);

      await expectAccessible(tester);
      handle.dispose();
    });
  }
}
