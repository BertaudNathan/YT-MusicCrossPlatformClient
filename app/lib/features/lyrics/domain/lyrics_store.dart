import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';

/// Paroles des titres téléchargés d'un compte, gardées dans son espace
/// (US-LYRICS-03).
abstract interface class LyricsStore {
  /// Une absence de paroles est gardée aussi, mais vérifiée à nouveau après
  /// ce délai : elles arrivent parfois longtemps après le titre.
  static const absence = Duration(days: 30);

  /// Ce qu'on sait de [track] à [now] : ses paroles, [LyricsFailure.none]
  /// s'il n'en a pas, ou `null` s'il faut les demander.
  Future<Result<Lyrics, LyricsFailure>?> of(LyricsTrackId track, DateTime now);

  /// Titres dont il n'y a rien à demander à [now].
  Future<Set<LyricsTrackId>> settled(DateTime now);

  /// Garde les paroles de [track], ou leur absence, demandées à [at] ; sans
  /// effet si le titre n'est plus téléchargé.
  Future<void> keep(LyricsTrackId track, Lyrics? lyrics, DateTime at);
}
