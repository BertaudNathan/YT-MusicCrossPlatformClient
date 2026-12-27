import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/sealed_audio_file.dart';

final Uint8List _key = Uint8List.fromList(List.filled(32, 7));

/// Audio WebM de test : son en-tête, puis des octets reconnaissables.
Uint8List _webm(int length) => Uint8List.fromList([
  0x1A, 0x45, 0xDF, 0xA3, //
  for (var i = 4; i < length; i++) i % 251,
]);

void main() {
  late Directory folder;
  late File plain;
  late File sealed;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('sealed');
    plain = File('${folder.path}/plain');
    sealed = File('${folder.path}/sealed');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<void> seal(Uint8List audio, {String context = 'track'}) async {
    plain.writeAsBytesSync(audio);
    await sealAudioFile(
      plain: plain,
      sealed: sealed,
      key: _key,
      context: context,
    );
  }

  Future<SealedAudioFile> open({Uint8List? key, String context = 'track'}) =>
      SealedAudioFile.open(sealed, key: key ?? _key, context: context);

  Future<List<int>> read(
    SealedAudioFile file, [
    int start = 0,
    int? end,
  ]) async => [
    await for (final part in file.read(start, end ?? file.length)) ...part,
  ];

  test('should give back the audio, whole or by range', () async {
    const block = SealedAudioFile.blockSize;
    // Moins d'un bloc, un bloc juste, plusieurs blocs et un reste.
    for (final length in [100, block, 2 * block, 2 * block + 333]) {
      final audio = _webm(length);
      await seal(audio);
      final file = await open();

      expect(file.length, length);
      expect(await read(file), audio);
      expect(await read(file, 10, 90), audio.sublist(10, 90));
      expect(await read(file, length - 5), audio.sublist(length - 5));
    }
  });

  test('should read across blocks', () async {
    const block = SealedAudioFile.blockSize;
    final audio = _webm(3 * block);
    await seal(audio);

    expect(
      await read(await open(), block - 3, 2 * block + 3),
      audio.sublist(block - 3, 2 * block + 3),
    );
  });

  test('should not leave the audio readable on disk', () async {
    await seal(_webm(5000));
    final bytes = sealed.readAsBytesSync();

    final clear = _webm(5000).sublist(100, 116);
    for (var i = 0; i + 16 <= bytes.length; i++) {
      expect(bytes.sublist(i, i + 16), isNot(clear));
    }
  });

  test('should never seal the same audio twice the same way', () async {
    await seal(_webm(500));
    final first = sealed.readAsBytesSync();
    await seal(_webm(500));

    expect(sealed.readAsBytesSync(), isNot(first));
  });

  test('should refuse another key or another track', () async {
    await seal(_webm(500));

    await expectLater(
      open(key: Uint8List(32)),
      throwsA(isA<CorruptedAudioException>()),
    );
    await expectLater(
      open(context: 'other'),
      throwsA(isA<CorruptedAudioException>()),
    );
  });

  test('should notice a changed, cut or swapped file', () async {
    const block = SealedAudioFile.blockSize;
    await seal(_webm(3 * block));
    final good = sealed.readAsBytesSync();
    const header = SealedAudioFile.headerSize;
    const stored = block + 16;

    final changed = Uint8List.fromList(good)..[header + stored + 5] ^= 1;
    final cut = good.sublist(0, good.length - stored);
    final swapped = Uint8List.fromList([
      ...good.sublist(0, header + stored),
      ...good.sublist(header + 2 * stored, header + 3 * stored),
      ...good.sublist(header + stored, header + 2 * stored),
    ]);
    for (final bad in [changed, cut, swapped]) {
      sealed.writeAsBytesSync(bad);
      await expectLater(
        () async => await read(await open()),
        throwsA(isA<CorruptedAudioException>()),
      );
    }
  });

  test('should refuse an empty or foreign file', () async {
    for (final bytes in [<int>[], List.filled(200, 0)]) {
      sealed.writeAsBytesSync(bytes);
      await expectLater(open(), throwsA(isA<CorruptedAudioException>()));
    }
  });

  test('should tell WebM from MP4', () async {
    await seal(_webm(100));
    expect((await open()).contentType, 'audio/webm');

    final mp4 = Uint8List(100)..setAll(4, 'ftyp'.codeUnits);
    await seal(mp4);
    expect((await open()).contentType, 'audio/mp4');
  });

  test('should not seal what is not audio', () async {
    // Portail Wi-Fi qui répond 200 avec une page web.
    plain.writeAsStringSync('<html>Connectez-vous</html>');

    await expectLater(
      sealAudioFile(plain: plain, sealed: sealed, key: _key, context: 'track'),
      throwsA(isA<CorruptedAudioException>()),
    );
    expect(sealed.existsSync(), isFalse);
  });
}
