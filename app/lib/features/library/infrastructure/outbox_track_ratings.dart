import 'dart:convert';

import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/features/library/domain/kept_library.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/track_rating.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';

/// Notes appliquées à la bibliothèque gardée et mises dans la file d'envoi
/// de l'espace du compte. Le détail garde le titre au format du contrat
/// (`LikedTrack`), pour le montrer avant son envoi.
final class OutboxTrackRatings implements TrackRatings {
  const new(this._kept, this._outbox, this._clock);

  final KeptLibrary _kept;
  final Outbox _outbox;
  final Clock _clock;

  @override
  Future<void> rateAll(List<TrackRating> ratings) async {
    final library = await _kept.watch().first;
    if (library != null) await _kept.keep(library.rated(ratings));
    for (final rating in ratings) {
      await _outbox.put(
        operation: trackRatingOperation,
        target: rating.track.id.value,
        payload: _payloadOf(rating),
        at: _clock.now(),
      );
    }
  }

  @override
  Future<List<TrackRating>> pending() async =>
      _ratingsOf(await _outbox.pending());

  @override
  Stream<List<TrackRating>> watchPending() => _outbox.watch().map(
    (changes) => _ratingsOf([
      for (final change in changes)
        if (!change.failed) change,
    ]),
  );

  static List<TrackRating> _ratingsOf(List<PendingChange> changes) => [
    for (final change in changes)
      if (change.operation == trackRatingOperation) ?trackRatingOf(change),
  ];

  static String _payloadOf(TrackRating rating) {
    final track = rating.track;
    return jsonEncode({
      'liked': rating.liked,
      'track': accountTrackJson((
        id: track.id,
        title: track.title,
        artists: track.artists,
        album: track.album,
        duration: track.duration,
        artwork: track.artwork,
      )),
    });
  }
}

/// Note relue dans une modification de la file, revalidée comme toute
/// entrée externe ; `null` si elle est illisible.
TrackRating? trackRatingOf(PendingChange change) {
  final Object? decoded;
  try {
    decoded = jsonDecode(change.payload);
  } on FormatException {
    return null;
  }
  if (decoded case {'liked': final bool liked, 'track': final Object? raw}) {
    final fields = accountTrackFrom(raw);
    if (fields == null) return null;
    return TrackRating(
      liked: liked,
      track: LikedTrack(
        id: fields.id,
        title: fields.title,
        artists: fields.artists,
        album: fields.album,
        duration: fields.duration,
        artwork: fields.artwork,
      ),
    );
  }
  return null;
}
