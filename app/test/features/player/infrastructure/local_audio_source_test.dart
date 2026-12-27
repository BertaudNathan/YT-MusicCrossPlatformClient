import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/infrastructure/just_audio_engine.dart';
import 'package:ytmusic_client/features/player/infrastructure/local_audio_source.dart';

final class _Player extends Mock implements AudioPlayer;

final class _Audio implements LocalAudio {
  const new();

  static final Uint8List _bytes = Uint8List.fromList([0, 1, 2, 3, 4, 5]);

  @override
  String get contentType => 'audio/webm';

  @override
  int get length => _bytes.length;

  @override
  Stream<Uint8List> read(int start, int end) =>
      Stream.value(_bytes.sublist(start, end));
}

void main() {
  setUpAll(() => registerFallbackValue(LocalAudioSource(const _Audio())));

  test('should give the player the part it asks for', () async {
    final source = LocalAudioSource(const _Audio());

    final whole = await source.request();
    final part = await source.request(2, 4);
    final rest = await source.request(4, 99);

    expect((whole.sourceLength, whole.contentLength, whole.offset), (6, 6, 0));
    expect(whole.contentType, 'audio/webm');
    expect((part.contentLength, part.offset), (2, 2));
    expect(await part.stream.expand((bytes) => bytes).toList(), [2, 3]);
    expect(await rest.stream.expand((bytes) => bytes).toList(), [4, 5]);
  });

  test('should load a local track without any address', () async {
    final player = _Player();
    when(() => player.setAudioSource(any()))
        .thenAnswer((_) async => const Duration(minutes: 5));

    final outcome = await JustAudioEngine(player).load(const _Audio());

    expect(outcome.fold((d) => d, (_) => null), const Duration(minutes: 5));
    verify(() => player.setAudioSource(any(that: isA<LocalAudioSource>())))
        .called(1);
    verifyNever(() => player.setUrl(any(), headers: any(named: 'headers')));
  });
}
