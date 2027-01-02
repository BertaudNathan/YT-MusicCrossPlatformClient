import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_source.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';
import 'package:ytmusic_client/features/lyrics/infrastructure/http_lyrics.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';

/// Paroles, demandées avec le client HTTP authentifié.
final lyricsSourceProvider = Provider<LyricsSource>(
  (ref) => HttpLyrics(ref.watch(authenticatedApiClientProvider)),
);

/// Paroles du titre en cours, demandées dans la langue d'un code (`fr`) et
/// gardées tant qu'il joue. Rien n'est demandé tant que personne ne les
/// regarde. `null` sans titre en cours.
final FutureProviderFamily<Result<Lyrics, LyricsFailure>?, String>
currentLyricsProvider =
    FutureProvider.family<Result<Lyrics, LyricsFailure>?, String>((
      ref,
      languageCode,
    ) async {
      final playing = ref.watch(
        playerControllerProvider.select((state) => state.track?.id),
      );
      if (playing == null) return null;
      return switch (LyricsTrackId.create(playing.value)) {
        Err(:final failure) => Err(failure),
        Success(value: final track) =>
          await ref
              .watch(lyricsSourceProvider)
              .of(track, languageCode: languageCode),
      };
    });
