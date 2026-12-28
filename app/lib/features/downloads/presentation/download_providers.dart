import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/artwork_cache_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/downloads/application/download_manager.dart';
import 'package:ytmusic_client/features/downloads/application/download_storage.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/domain/download_store.dart';
import 'package:ytmusic_client/features/downloads/domain/download_transfers.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/download_platform.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/drift_download_artworks.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/drift_download_credits.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/drift_download_store.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/settings/presentation/download_settings_controller.dart';

/// Téléchargements de la plateforme ; aucun sans le choix de `main.dart`
/// (web, tests).
final downloadPlatformProvider = Provider<DownloadPlatform>(
  (ref) => const NoDownloads(),
);

/// Téléchargements du compte connecté, ou `null` sans espace ouvert.
final downloadStoreProvider = Provider<DownloadStore?>((ref) {
  final db = ref.watch(readySpaceProvider).db;
  return db == null ? null : DriftDownloadStore(db);
});

/// Images des titres téléchargés, ou `null` sans espace ouvert.
final downloadArtworksProvider = Provider<DownloadArtworks?>((ref) {
  final db = ref.watch(readySpaceProvider).db;
  return db == null ? null : DriftDownloadArtworks(db);
});

/// Ménage à la déconnexion et au changement de compte : aucun transfert ne
/// continue et rien ne reste en clair ; les titres pas encore reçus seront
/// redemandés à la reconnexion. À garder écouté par la racine de l'app.
final downloadSweepProvider = Provider<DownloadSweep>((ref) {
  final sweep = DownloadSweep(ref.watch(downloadPlatformProvider));
  ref.listen(
    authStateProvider,
    (_, state) => sweep.follow(state),
    fireImmediately: true,
  );
  return sweep;
});

/// Ménage des transferts, un à la fois.
final class DownloadSweep {
  new(this._platform);

  final DownloadPlatform _platform;

  /// Fin du dernier ménage : le compte suivant l'attend avant de demander
  /// ses titres, sinon ils seraient arrêtés avec les autres.
  Future<void> done = Future.value();

  AccountId? _owner;

  /// Suit le nouvel état de connexion [state]. Une session expirée garde ses
  /// transferts : le même compte se reconnecte le plus souvent.
  void follow(AuthState state) {
    switch (state) {
      case Unauthenticated():
        _owner = null;
        _start();
      case Authenticated(:final account):
        if (_owner != null && _owner != account.id) _start();
        _owner = account.id;
      case SessionExpired(:final account):
        _owner = account.id;
      case Unknown():
        return;
    }
  }

  // Un échec est rattrapé au prochain ménage.
  void _start() {
    done = done.then((_) => _platform.sweep()).onError((_, _) {});
  }
}

/// Téléchargements en route du compte connecté ; `null` sans espace chiffré
/// ouvert ou sur le web.
final downloadManagerProvider = FutureProvider<DownloadManager?>((ref) async {
  final (:account, db: _) = ref.watch(readySpaceProvider);
  final store = ref.watch(downloadStoreProvider);
  final artworks = ref.watch(downloadArtworksProvider);
  final platform = ref.watch(downloadPlatformProvider);
  final sweep = ref.watch(downloadSweepProvider);
  if (account == null || store == null || artworks == null) return null;
  final space = await ref.read(accountSpacesProvider).spaceOf(account);
  await sweep.done;
  if (!ref.mounted) return null;
  final opened = await space.fold(
    (space) => platform.open(
      space,
      ref.read(sessionKeeperProvider),
      () => ref.read(downloadSettingsProvider).quality,
    ),
    (_) async => null,
  );
  if (opened == null || !ref.mounted) return null;
  _followWifiChoice(ref, opened.transfers);
  final manager = _managerOf(ref, store, artworks, opened);
  ref.onDispose(() => unawaited(manager.close()));
  await manager.open();
  return manager;
});

DownloadManager _managerOf(
  Ref ref,
  DownloadStore store,
  DownloadArtworks artworks,
  OpenedDownloads opened,
) => DownloadManager(
  store: store,
  artworks: artworks,
  transfers: opened.transfers,
  vault: opened.vault,
  storage: DownloadStorage(
    store: store,
    vault: opened.vault,
    limit: () => ref.read(downloadSettingsProvider).quota.bytes,
  ),
  clock: ref.read(clockProvider),
  fetchImage: ref.read(artworkCacheProvider).bytesOf,
);

/// Fait suivre aux transferts le choix « Wi-Fi uniquement », dès leur
/// ouverture puis à chaque changement (US-OFFLINE-03).
void _followWifiChoice(Ref ref, DownloadTransfers transfers) => ref.listen(
  downloadSettingsProvider.select((settings) => settings.wifiOnly),
  (_, only) => unawaited(transfers.useWifiOnly(only: only)),
  fireImmediately: true,
);

/// Donne aux téléchargements les pages d'artistes et d'album que la
/// bibliothèque apprend après coup.
final downloadCreditsProvider = Provider<void>((ref) {
  final db = ref.watch(readySpaceProvider).db;
  if (db == null) return;
  final credits = DriftDownloadCredits(db);
  Future<void> complete() async {
    if (!await credits.complete() || !ref.mounted) return;
    // Les photos des artistes sont gardées avec les titres.
    ref.read(downloadManagerProvider).value?.keepImages();
  }

  // Un échec (compte changé en route) est rattrapé au prochain changement.
  void start() => unawaited(complete().onError((_, _) {}));
  final changes = credits.sourceChanges.listen((_) => start());
  ref.onDispose(changes.cancel);
  start();
});

/// Reprend les téléchargements au retour du réseau, et complète leurs
/// crédits ; à garder écouté tant que l'app est ouverte.
final downloadResumeProvider = Provider<void>((ref) {
  ref
    ..listen(downloadCreditsProvider, (_, _) {})
    ..listen(downloadManagerProvider, (_, _) {})
    ..listen(connectivityStatusProvider, (before, now) {
      final back =
          before?.value == ConnectivityStatus.offline &&
          now.value == ConnectivityStatus.online;
      if (!back) return;
      final manager = ref.read(downloadManagerProvider).value;
      if (manager != null) unawaited(manager.resume());
    });
});

/// Téléchargements du compte, du dernier demandé au premier.
final StreamProvider<List<Download>> downloadsProvider =
    StreamProvider<List<Download>>(
      (ref) => ref.watch(downloadStoreProvider)?.watch() ?? Stream.value([]),
    );

/// Où en est chaque titre téléchargé.
final downloadStatusesProvider = Provider<Map<DownloadId, DownloadStatus>>((
  ref,
) {
  final downloads = ref.watch(downloadsProvider);
  // Pendant un changement de compte, `value` garde la liste du précédent.
  if (downloads.isLoading) return const {};
  return {
    for (final download in downloads.value ?? const <Download>[])
      download.id: download.status,
  };
});

/// Part reçue des titres en cours, de 0 à 1.
final StreamProvider<Map<DownloadId, double>> downloadProgressProvider =
    StreamProvider<Map<DownloadId, double>>(
      (ref) =>
          ref.watch(downloadManagerProvider).value?.progress ??
          const Stream.empty(),
    );
