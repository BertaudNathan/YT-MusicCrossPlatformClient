import 'dart:async';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/domain/download_settings.dart';
import 'package:ytmusic_client/core/infrastructure/artwork_cache.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/artwork_cache_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_transfers.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/download_platform.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_artwork.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/downloaded_tracks.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/download_settings_controller.dart';

import '../../auth/application/auth_fakes.dart';
import '../../auth/application/space_fakes.dart';
import '../../auth/presentation/space_switch_harness.dart';
import '../../settings/settings_fakes.dart';
import '../download_samples.dart';
import 'download_doubles.dart';

final class _Harness {
  new({this._on}) {
    addTearDown(container.dispose);
    addTearDown(statuses.close);
  }

  final DownloadPlatform? _on;
  final platform = FakeDownloadPlatform();
  final space = SpaceSwitch();
  final statuses = StreamController<ConnectivityStatus>();

  late final container = ProviderContainer(
    overrides: [
      ...space.overrides,
      accountSpacesProvider.overrideWithValue(FakeAccountSpaces()),
      artworkCacheProvider.overrideWithValue(const NetworkArtwork()),
      downloadPlatformProvider.overrideWithValue(_on ?? platform),
      connectivityStatusProvider.overrideWith((ref) => statuses.stream),
      settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
      initialDownloadSettingsProvider.overrideWithValue(
        const DownloadSettings(quality: AudioQuality.low),
      ),
    ],
  );

  DownloadSettingsController get settings =>
      container.read(downloadSettingsProvider.notifier);

  /// Branche tout comme l'app le fait.
  Future<void> open() async {
    container
      ..listen(downloadSweepProvider, (_, _) {})
      ..listen(downloadResumeProvider, (_, _) {})
      ..listen(downloadsProvider, (_, _) {})
      ..listen(downloadStatusesProvider, (_, _) {})
      ..listen(localTracksProvider, (_, _) {})
      ..listen(artworkImageOfProvider, (_, _) {});
    await settle();
  }

  Future<void> settle() => Future.delayed(const Duration(milliseconds: 50));

  Future<void> download() async {
    await container.read(downloadManagerProvider).value!.request([getLucky]);
    platform.opened.last.transfers.tell(TransferReceived(getLucky.id, 'f'));
    await settle();
  }
}

TrackId get _track =>
    TrackId.create(getLucky.id.value)
        .fold((id) => id, (f) => throw StateError(f.code));

void main() {
  test('should download in the quality chosen for downloads', () async {
    final harness = _Harness();
    await harness.open();

    expect(harness.platform.quality!(), AudioQuality.low);
    await harness.settings.chooseQuality(AudioQuality.normal);
    expect(harness.platform.quality!(), AudioQuality.normal);
  });

  test('should hold the transfers until Wi-Fi, as chosen', () async {
    final harness = _Harness();
    await harness.open();
    final transfers = harness.platform.opened.single.transfers;

    expect(transfers.wifiOnly, isTrue);
    await harness.settings.chooseWifiOnly(only: false);
    expect(transfers.wifiOnly, isFalse);
  });

  test('should offer a received track to the player', () async {
    final harness = _Harness();
    await harness.open();
    final tracks = harness.container.read(localTracksProvider);
    expect(tracks.available, isEmpty);

    await harness.download();

    expect(tracks.available, {_track});
    final audio = await tracks.audioOf(_track);
    expect(audio?.length, 3);
    expect(await audio?.read(1, 3).first, [2, 3]);
    // Le lecteur garde la même source : la lecture n'est pas interrompue.
    expect(harness.container.read(localTracksProvider), same(tracks));
  });

  test('should hide the downloads and stop them for another account', () async {
    final harness = _Harness();
    await harness.open();
    await harness.download();

    harness.space.switchAccount(harness.container);
    await harness.settle();

    expect(harness.container.read(localTracksProvider).available, isEmpty);
    expect(harness.container.read(downloadStatusesProvider), isEmpty);
    expect(harness.platform.opened.single.transfers.closed, isTrue);
    expect(harness.platform.sweeps, 1);
  });

  test('should ask again what is missing when the network is back', () async {
    final harness = _Harness();
    await harness.open();
    harness.statuses.add(ConnectivityStatus.online);
    await harness.container.read(downloadManagerProvider).value!.request([
      getLucky,
    ]);
    final transfers = harness.platform.opened.single.transfers
      ..tell(TransferInterrupted(getLucky.id));
    harness.statuses.add(ConnectivityStatus.offline);
    await harness.settle();
    transfers.asked.clear();

    harness.statuses.add(ConnectivityStatus.online);
    await harness.settle();

    expect(transfers.asked, [getLucky.id]);
  });

  test('should complete the credits once the library knows them', () async {
    final harness = _Harness();
    await harness.open();
    final db = harness.container.read(readySpaceProvider).db!;
    await harness.container.read(downloadManagerProvider).value!.request([
      DownloadTrack(
        id: getLucky.id,
        title: getLucky.title,
        artists: const [Credit('Daft Punk - Topic')],
      ),
    ]);

    await db
        .into(db.likedTrackEntries)
        .insert(
          LikedTrackEntriesCompanion.insert(
            videoId: getLucky.id.value,
            position: 0,
            title: getLucky.title,
            artists: creditsJson(getLucky.artists),
            album: Value(albumJson(getLucky.album)),
          ),
        );
    await harness.settle();

    final shown = harness.container.read(downloadsProvider).value!.single;
    expect(shown.track.artists, getLucky.artists);
    expect(shown.track.album, getLucky.album);
  });

  test('should download nothing on the web', () async {
    final harness = _Harness(on: const NoDownloads());
    await harness.open();

    expect(harness.container.read(downloadManagerProvider).value, isNull);
  });

  test('should show the kept pictures before those of the cache', () async {
    final harness = _Harness();
    await harness.open();
    final kept = Uri.parse('https://lh3.googleusercontent.com/kept');
    await harness.container
        .read(downloadArtworksProvider)!
        .keep(kept, Uint8List.fromList([1]));
    await harness.settle();

    final imageOf = harness.container.read(artworkImageOfProvider);

    expect(imageOf(kept), isA<DownloadedArtwork>());
    expect(
      imageOf(Uri.parse('https://lh3.googleusercontent.com/x')),
      isNot(isA<DownloadedArtwork>()),
    );
  });

  group('DownloadSweep', () {
    test('should sweep at sign-out and between accounts only', () async {
      final platform = FakeDownloadPlatform();
      final sweep = DownloadSweep(platform);
      final counts = <int>[];
      for (final state in [
        const Unknown(),
        Authenticated(testAccount),
        SessionExpired(testAccount),
        Authenticated(testAccount),
        Authenticated(otherAccount),
        const Unauthenticated(),
      ]) {
        sweep.follow(state);
        await sweep.done;
        counts.add(platform.sweeps);
      }

      expect(counts, [0, 0, 0, 0, 1, 2]);
    });

    test('should survive a failed sweep', () async {
      final platform = FakeDownloadPlatform()
        ..sweeping = () async => throw StateError('locked');
      final sweep = DownloadSweep(platform)..follow(const Unauthenticated());

      await expectLater(sweep.done, completes);
    });

    test('should open the downloads only once the sweep is over', () async {
      final sweeping = Completer<void>();
      final harness = _Harness();
      harness.platform.sweeping = () => sweeping.future;
      harness.container
          .read(downloadSweepProvider)
          .follow(const Unauthenticated());
      await harness.open();
      expect(harness.platform.opened, isEmpty);

      sweeping.complete();
      await harness.settle();

      expect(harness.platform.opened, hasLength(1));
    });
  });
}
