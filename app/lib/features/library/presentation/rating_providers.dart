import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/library/application/rate_track.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/track_rating.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_track_ratings.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';

/// Titres aimés ou plus aimés, appliqués à la bibliothèque gardée et mis en
/// file d'envoi.
final trackRatingsProvider = Provider<TrackRatings>(
  (ref) => OutboxTrackRatings(
    ref.watch(keptLibraryProvider),
    ref.watch(outboxProvider),
    ref.watch(clockProvider),
  ),
);

/// Notes pas encore envoyées au compte.
final StreamProvider<List<TrackRating>> pendingRatingsProvider =
    StreamProvider.autoDispose<List<TrackRating>>(
      (ref) => ref.watch(trackRatingsProvider).watchPending(),
    );

/// Titres aimés sur l'appareil : ceux de la bibliothèque gardée, avec les
/// notes pas encore envoyées, même sans bibliothèque synchronisée.
final Provider<Set<LibraryId>> likedTrackIdsProvider =
    Provider.autoDispose<Set<LibraryId>>((ref) {
      final library =
          ref.watch(libraryProvider).value ??
          Library(syncedAt: DateTime.utc(1970));
      final pending = ref.watch(pendingRatingsProvider).value ?? const [];
      return {for (final track in library.rated(pending).likedTracks) track.id};
    });

/// Aime [track], ou ne l'aime plus, puis l'envoie au compte dès que possible.
Future<void> rateTrack(
  WidgetRef ref,
  LikedTrack track, {
  required bool liked,
}) => rateTracks(ref, [track], liked: liked);

/// Aime [tracks], ou ne les aime plus, de la même façon.
Future<void> rateTracks(
  WidgetRef ref,
  List<LikedTrack> tracks, {
  required bool liked,
}) async {
  final sent = _sender(ref);
  await RateTracks(ref.read(trackRatingsProvider))(tracks, liked: liked);
  unawaited(sent());
}

/// Envoi des notes, préparé avant de les enregistrer : l'écran qui les
/// demande peut avoir disparu ensuite. Sans bibliothèque gardée, la note
/// envoyée ne serait plus visible : la bibliothèque est alors synchronisée,
/// le compte la connaissant déjà.
Future<void> Function() _sender(WidgetRef ref) {
  final replay = ref.read(outboxReplayProvider.notifier);
  final kept = ref.read(keptLibraryProvider);
  final sync = ref.read(syncLibraryProvider);
  return () async {
    await replay.replay();
    if (await kept.watch().first == null) await sync();
  };
}
