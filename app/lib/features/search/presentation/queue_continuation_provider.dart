import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/application/queue_continuation.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/presentation/play_results.dart';
import 'package:ytmusic_client/features/search/presentation/radio_launcher.dart';
import 'package:ytmusic_client/features/settings/presentation/continue_with_radio_controller.dart';

/// Enchaînement de la file du compte connecté sur une radio (US-QUEUE-05),
/// demandée dans la langue d'un code (`fr`).
final ProviderFamily<QueueContinuation, String> queueContinuationProvider =
    Provider.autoDispose.family<QueueContinuation, String>((ref, language) {
      final continuation = QueueContinuation(
        ref.watch(playbackSessionProvider),
        similarTo: (last) => _radioOf(ref, last, language),
        enabled: () => ref.read(continueWithRadioProvider),
      );
      ref.onDispose(() => unawaited(continuation.dispose()));
      return continuation;
    });

/// Un échec ne dit rien : l'utilisateur n'a rien demandé, et la file finit
/// comme elle l'aurait fait.
Future<List<QueuedTrack>?> _radioOf(
  Ref ref,
  QueuedTrack last,
  String languageCode,
) async {
  final seed = CatalogId.create(
    CatalogKind.track,
    last.id.value,
  ).fold<CatalogId?>((id) => id, (_) => null);
  if (seed == null) return null;
  final radio = await ref
      .read(radiosProvider)
      .from(seed, languageCode: languageCode);
  return switch (radio) {
    Success(value: final results) => [
      for (final result in results) ?queuedTrackOf(result),
    ],
    Err() => null,
  };
}
