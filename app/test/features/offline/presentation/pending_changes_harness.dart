import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../library/application/library_fakes.dart';

/// Envoi factice : répond [outcome] et retient les cibles envoyées.
final class FakeSender implements ChangeSender {
  SendOutcome outcome = SendOutcome.sent;
  final targets = <String>[];

  @override
  Future<SendOutcome> send(PendingChange change) async {
    targets.add(change.target);
    return outcome;
  }
}

/// Note d'un titre, au format de la file d'envoi.
String ratingPayload(String title, {required bool liked}) =>
    '{"liked":$liked,"track":{"videoId":"5NV6Rdv1a3I","title":"$title"}}';

/// Un widget des modifications en attente, branché sur une file en mémoire,
/// un envoi et un accès au serveur pilotés par le test.
final class PendingChangesHarness {
  final outbox = MemoryOutbox();
  final sender = FakeSender();
  final library = FakeLibraryRepository();
  final statuses = StreamController<ConnectivityStatus>.broadcast();

  /// Ajoute une note ; [failed] la marque refusée.
  Future<PendingChange> add(String title, {bool failed = false}) async {
    await outbox.put(
      operation: 'track.rating',
      target: title,
      payload: ratingPayload(title, liked: true),
      at: DateTime.utc(2026, 12, 17, 9),
    );
    // Lue sans flux : un flux n'avance pas dans le temps simulé du test.
    final change = (await outbox.pending()).last;
    if (failed) await outbox.markFailed(change.id);
    return change;
  }

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          outboxProvider.overrideWithValue(outbox),
          changeSendersProvider.overrideWithValue({'track.rating': sender}),
          libraryRepositoryProvider.overrideWithValue(library),
          connectivityStatusProvider.overrideWith((ref) => statuses.stream),
        ],
        child: MaterialApp(
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tell(WidgetTester tester, ConnectivityStatus status) async {
    statuses.add(status);
    await tester.pumpAndSettle();
  }
}
