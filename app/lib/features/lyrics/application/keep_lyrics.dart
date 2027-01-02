import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_source.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_store.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';

/// Garde sur l'appareil les paroles des titres téléchargés (US-LYRICS-03) :
/// une demande à la fois, et un passage à la fois. Ce qui manque encore le
/// sera au passage suivant.
final class KeepLyrics {
  new({
    required this._source,
    required this._store,
    required this._clock,
    required this._languageCode,
  });

  final LyricsSource _source;
  final LyricsStore _store;
  final Clock _clock;
  final String _languageCode;

  /// Réponses illisibles : pas redemandées avant la prochaine ouverture.
  final _unreadable = <LyricsTrackId>{};
  Future<void> _last = Future.value();
  bool _closed = false;

  /// Demande les paroles de [tracks] qui ne sont pas encore connues. Un échec
  /// (réseau, compte changé) ne dit rien : l'utilisateur n'attend rien.
  Future<void> call(Set<LyricsTrackId> tracks) =>
      _last = _last.then((_) => _pass(tracks)).onError((_, _) {});

  /// Rien n'est plus demandé ni gardé.
  void close() => _closed = true;

  Future<void> _pass(Set<LyricsTrackId> tracks) async {
    if (_closed) return;
    final settled = await _store.settled(_clock.now());
    final missing = tracks.difference(settled).difference(_unreadable);
    for (final track in missing) {
      if (_closed || !await _keep(track)) return;
    }
  }

  /// Faux s'il est inutile de demander les suivantes maintenant.
  Future<bool> _keep(LyricsTrackId track) async {
    final answer = await _source.of(track, languageCode: _languageCode);
    if (_closed) return false;
    switch (answer) {
      case Success(value: final lyrics):
        await _store.keep(track, lyrics, _clock.now());
      case Err(failure: LyricsFailure.none):
        await _store.keep(track, null, _clock.now());
      case Err(failure: LyricsFailure.unexpected):
        _unreadable.add(track);
      case Err():
        return false;
    }
    return true;
  }
}
