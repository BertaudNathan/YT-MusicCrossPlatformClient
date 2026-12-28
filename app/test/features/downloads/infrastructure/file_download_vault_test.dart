import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/file_download_vault.dart';

import '../download_samples.dart';

final Uint8List _audio = Uint8List.fromList([
  0x1A, 0x45, 0xDF, 0xA3, //
  for (var i = 0; i < 700000; i++) i % 251,
]);

void main() {
  late Directory root;
  late Directory folder;
  late File received;
  late FileDownloadVault vault;

  setUp(() {
    root = Directory.systemTemp.createTempSync('vault');
    folder = Directory('${root.path}/downloads');
    received = File('${root.path}/received')..writeAsBytesSync(_audio);
    vault = FileDownloadVault(folder, key: List.filled(32, 1));
  });
  tearDown(() => root.deleteSync(recursive: true));

  test('should seal the audio and erase what was received', () async {
    expect(await vault.seal(getLucky.id, received.path), isTrue);

    expect(received.existsSync(), isFalse);
    final audio = await vault.open(getLucky.id, onCorrupted: () {});
    expect(audio?.contentType, 'audio/webm');
    expect(audio?.length, _audio.length);
    expect([
      await for (final part in audio!.read(0, audio.length)) ...part,
    ], _audio);
  });

  test('should erase what was received even when it is not audio', () async {
    received.writeAsStringSync('<html></html>');

    expect(await vault.seal(getLucky.id, received.path), isFalse);
    expect(received.existsSync(), isFalse);
    expect(folder.listSync(), isEmpty);
  });

  test('should not seal a file that is gone', () async {
    expect(await vault.seal(getLucky.id, '${root.path}/none'), isFalse);
  });

  test('should not open a missing or renamed file', () async {
    expect(await vault.open(getLucky.id, onCorrupted: () {}), isNull);

    await vault.seal(getLucky.id, received.path);
    folder.listSync().single.renameSync(
      '${folder.path}/${giveLife.id.fileName}',
    );
    expect(await vault.open(giveLife.id, onCorrupted: () {}), isNull);
  });

  test('should tell when a block read later was changed', () async {
    await vault.seal(getLucky.id, received.path);
    final file = folder.listSync().single as File;
    final bytes = file.readAsBytesSync();
    file.writeAsBytesSync(bytes..[bytes.length - 1] ^= 1);
    var corrupted = 0;

    final audio = await vault.open(getLucky.id, onCorrupted: () => corrupted++);
    await expectLater(
      audio!.read(0, audio.length).drain<void>(),
      throwsA(anything),
    );

    expect(corrupted, 1);
  });

  test('should measure the audio it keeps', () async {
    expect(await vault.sizesOf([getLucky.id]), isEmpty);

    await vault.seal(getLucky.id, received.path);

    final sizes = await vault.sizesOf([getLucky.id, giveLife.id]);
    expect(sizes, {
      getLucky.id: (folder.listSync().single as File).lengthSync(),
    });
    expect(sizes[getLucky.id], greaterThan(_audio.length));
  });

  test('should delete the audio, known or not', () async {
    await vault.seal(getLucky.id, received.path);

    await vault.delete([getLucky.id, giveLife.id]);

    expect(folder.listSync(), isEmpty);
  });
}
