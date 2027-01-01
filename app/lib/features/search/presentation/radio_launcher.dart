import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/radios.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/infrastructure/http_radios.dart';
import 'package:ytmusic_client/features/search/presentation/play_results.dart';

/// Radios, demandées avec le client HTTP authentifié.
final radiosProvider = Provider<Radios>(
  (ref) => HttpRadios(ref.watch(authenticatedApiClientProvider)),
);

/// Lance les radios ; survit à la page d'où l'une est demandée.
final radioLauncherProvider = Provider<RadioLauncher>(RadioLauncher.new);

/// Demande une radio puis la lit à la place de la file en cours
/// (US-HOME-02).
final class RadioLauncher {
  new(this._ref);

  final Ref _ref;

  // Seule la dernière radio demandée compte.
  int _request = 0;

  /// Lit la radio de [seed] ; rend la raison si c'est impossible, et `null`
  /// si elle joue ou si une autre demande l'a remplacée.
  Future<SearchFailure?> launch(CatalogId seed, String languageCode) async {
    final request = ++_request;
    final session = _ref.read(playbackSessionProvider);
    final radio = await _ref
        .read(radiosProvider)
        .from(seed, languageCode: languageCode);
    // Compte changé entre-temps : la radio n'est plus pour lui.
    if (request != _request ||
        !_ref.mounted ||
        !identical(session, _ref.read(playbackSessionProvider))) {
      return null;
    }
    switch (radio) {
      case Err(:final failure):
        return failure;
      case Success(value: final tracks):
        final queue = queueFrom(tracks, tracks.first);
        final player = _ref.read(playerControllerProvider.notifier);
        unawaited(player.playAll(queue.tracks, queue.index));
        return null;
    }
  }
}
