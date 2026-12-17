import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/offline_banner.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Bandeau seul, l'accès au serveur piloté par le test.
final class _Banner {
  final statuses = StreamController<ConnectivityStatus>();
  final announced = <String>[];

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
  }) async {
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        if (message case {'data': {'message': final String text}}) {
          announced.add(text);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityStatusProvider.overrideWith((ref) => statuses.stream),
        ],
        child: MaterialApp(
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Center(child: OfflineBanner())),
        ),
      ),
    );
  }

  Future<void> tell(WidgetTester tester, ConnectivityStatus status) async {
    statuses.add(status);
    await tester.pumpAndSettle();
  }
}

const _offline =
    "You're offline. Only what's kept on this device is available.";

void main() {
  testWidgets('should show nothing while the server answers', (tester) async {
    final banner = _Banner();
    await banner.pump(tester);

    await banner.tell(tester, ConnectivityStatus.online);

    expect(find.text(_offline), findsNothing);
    expect(banner.announced, isEmpty);
  });

  testWidgets('should show and announce the banner once offline', (
    tester,
  ) async {
    final banner = _Banner();
    await banner.pump(tester);

    await banner.tell(tester, ConnectivityStatus.offline);

    expect(find.text(_offline), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
    expect(banner.announced, [_offline]);
  });

  testWidgets('should hide the banner and announce the way back', (
    tester,
  ) async {
    final banner = _Banner();
    await banner.pump(tester);
    await banner.tell(tester, ConnectivityStatus.offline);

    await banner.tell(tester, ConnectivityStatus.online);

    expect(find.text(_offline), findsNothing);
    expect(banner.announced, [_offline, 'Back online']);
  });

  testWidgets('should speak French', (tester) async {
    final banner = _Banner();
    await banner.pump(tester, locale: const Locale('fr'));

    await banner.tell(tester, ConnectivityStatus.offline);

    expect(
      find.text(
        'Hors connexion. Seul le contenu gardé sur cet appareil est '
        'disponible.',
      ),
      findsOneWidget,
    );
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should be readable in the $name theme, at 200 %', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final banner = _Banner();
      await banner.pump(tester, theme: theme);

      await banner.tell(tester, ConnectivityStatus.offline);

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  }
}
