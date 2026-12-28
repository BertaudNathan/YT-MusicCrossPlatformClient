import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/downloads/application/download_manager.dart';
import 'package:ytmusic_client/features/downloads/application/download_storage.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/download_platform.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';

import '../../auth/application/auth_fakes.dart';
import '../download_fakes.dart';

/// Plateforme qui ouvre des transferts et un coffre factices.
final class FakeDownloadPlatform implements DownloadPlatform {
  final opened = <({FakeTransfers transfers, FakeVault vault})>[];
  int sweeps = 0;

  /// Qualité que relit chaque titre demandé, une fois ouverts.
  AudioQuality Function()? quality;

  /// Attente de chaque ménage.
  Future<void> Function() sweeping = () async {};

  @override
  bool get supported => true;

  @override
  bool waitsForWifi = true;

  @override
  Future<OpenedDownloads?> open(
    AccountSpace space,
    AccessTokenSource tokens,
    AudioQuality Function() quality,
  ) async {
    this.quality = quality;
    final downloads = (transfers: FakeTransfers(), vault: FakeVault());
    opened.add(downloads);
    return downloads;
  }

  @override
  Future<void> sweep() async {
    sweeps++;
    await sweeping();
  }
}

/// Téléchargements branchés sur des doubles, pour les pages.
final class DownloadDoubles {
  new({
    List<Download> downloads = const [],
    this.online = true,
    this.supported = true,
  }) : store = FakeDownloadStore(downloads);

  final FakeDownloadStore store;
  final transfers = FakeTransfers();
  final vault = FakeVault();
  final bool online;

  /// Retient l'ouverture des téléchargements jusqu'à sa fin.
  Completer<void>? opening;

  /// Faux : le web.
  final bool supported;

  late final _manager = DownloadManager(
    store: store,
    artworks: FakeDownloadArtworks(),
    transfers: transfers,
    vault: vault,
    storage: DownloadStorage(store: store, vault: vault, limit: () => null),
    clock: FakeClock(),
    fetchImage: (_) async => null,
  );

  /// Garde l'audio de [track], de [bytes] octets.
  void keepAudio(DownloadTrack track, int bytes) {
    vault.sealed[track.id] = 'audio';
    vault.sizes[track.id] = bytes;
  }

  /// Ouvre les téléchargements, comme `PlayerShell` dans l'app.
  Future<void> start(WidgetTester tester) async {
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
      ..listen(downloadManagerProvider, (_, _) {})
      ..listen(connectivityStatusProvider, (_, _) {});
    await tester.pumpAndSettle();
  }

  List<Override> get overrides => [
    downloadPlatformProvider.overrideWithValue(
      supported ? FakeDownloadPlatform() : const NoDownloads(),
    ),
    downloadStoreProvider.overrideWithValue(supported ? store : null),
    downloadManagerProvider.overrideWith((ref) async {
      if (!supported) return null;
      await opening?.future;
      await _manager.open();
      return _manager;
    }),
    connectivityStatusProvider.overrideWith(
      (ref) => Stream.value(
        online ? ConnectivityStatus.online : ConnectivityStatus.offline,
      ),
    ),
  ];
}
