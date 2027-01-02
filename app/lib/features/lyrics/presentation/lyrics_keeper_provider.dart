import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/lyrics/application/keep_lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';
import 'package:ytmusic_client/features/lyrics/presentation/lyrics_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/settings/presentation/download_settings_controller.dart';

/// Télécharge les paroles avec les titres, sauf réglage contraire
/// (US-LYRICS-03), dans la langue d'un code (`fr`) : dès qu'un titre est
/// reçu, au lancement et au retour du réseau. À garder écouté tant que le
/// compte est connecté.
final ProviderFamily<void, String> lyricsKeeperProvider = Provider.autoDispose
    .family<void, String>((ref, languageCode) {
      final wanted = ref.watch(
        downloadSettingsProvider.select((settings) => settings.lyrics),
      );
      final store = ref.watch(lyricsStoreProvider);
      if (!wanted || store == null) return;
      final keep = KeepLyrics(
        source: ref.watch(lyricsSourceProvider),
        store: store,
        clock: ref.watch(clockProvider),
        languageCode: languageCode,
      );
      ref
        ..onDispose(keep.close)
        ..listen(
          downloadStatusesProvider,
          (_, _) => unawaited(keep(_downloaded(ref))),
          fireImmediately: true,
        )
        ..listen(connectivityStatusProvider, (_, now) {
          if (now.value == ConnectivityStatus.online) {
            unawaited(keep(_downloaded(ref)));
          }
        });
    });

Set<LyricsTrackId> _downloaded(Ref ref) => {
  for (final MapEntry(key: id, value: status)
      in ref.read(downloadStatusesProvider).entries)
    if (status == DownloadStatus.done)
      ?LyricsTrackId.create(id.value).fold((id) => id, (_) => null),
};
