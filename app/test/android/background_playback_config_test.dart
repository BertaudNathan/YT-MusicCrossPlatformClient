import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// US-PLAYER-02, ADR 0012 : `audio_service` garde la lecture en vie dans un
// service de premier plan de type « lecture média ».
const _main = 'android/app/src/main';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('should declare the media playback service', () {
    final manifest = _read('$_main/AndroidManifest.xml');

    expect(
      manifest,
      contains('android:name="com.ryanheise.audioservice.AudioService"'),
    );
    expect(manifest, contains('android:foregroundServiceType="mediaPlayback"'));
    expect(
      manifest,
      contains('android:name="com.ryanheise.audioservice.MediaButtonReceiver"'),
    );
  });

  test('should ask only the permissions playback and downloads need', () {
    final manifest = _read('$_main/AndroidManifest.xml');
    final permissions = RegExp(
      'uses-permission android:name="android.permission.([A-Z_]+)"',
    ).allMatches(manifest).map((m) => m.group(1)).toSet();

    expect(permissions, {
      'INTERNET',
      'WAKE_LOCK',
      'FOREGROUND_SERVICE',
      'FOREGROUND_SERVICE_MEDIA_PLAYBACK',
      // Notification d'avancement des téléchargements (ADR 0030).
      'POST_NOTIFICATIONS',
    });
  });

  test('should share the Flutter engine with the playback service', () {
    final activity = _read(
      '$_main/kotlin/io/github/bertaudnathan/ytmusic_client/MainActivity.kt',
    );

    expect(activity, contains('class MainActivity : AudioServiceActivity()'));
  });

  test('should ship the download notification icon, kept in release', () {
    expect(
      File('$_main/res/drawable/notification_download.xml').existsSync(),
      isTrue,
    );
    expect(
      _read('$_main/res/raw/keep.xml'),
      contains('@drawable/notification_download'),
    );
  });

  test('should ship the like and shuffle icons of the media controls', () {
    for (final name in ['media_like', 'media_shuffle', 'media_shuffle_on']) {
      expect(File('$_main/res/drawable/$name.xml').existsSync(), isTrue);
    }
    // Nommées seulement depuis Dart : le réducteur de ressources les
    // supprimerait.
    expect(_read('$_main/res/raw/keep.xml'), contains('@drawable/media_*'));
  });
}
