// `StreamAudioSource` est marquée expérimentale, mais c'est la seule voie de
// `just_audio` pour lire un fichier déchiffré à la volée (ADR 0028).
// ignore_for_file: experimental_member_use
import 'package:just_audio/just_audio.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';

/// Donne au lecteur l'audio gardé sur l'appareil, morceau par morceau.
final class LocalAudioSource extends StreamAudioSource {
  new(this._audio);

  final LocalAudio _audio;

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    final from = (start ?? 0).clamp(0, _audio.length);
    final to = (end ?? _audio.length).clamp(from, _audio.length);
    return StreamAudioResponse(
      sourceLength: _audio.length,
      contentLength: to - from,
      offset: from,
      stream: _audio.read(from, to),
      contentType: _audio.contentType,
    );
  }
}
