import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _name = 'YT Music Client';

String _read(String path) => File(path).readAsStringSync();

/// Valeur de la clé [key] d'un fichier plist.
String? _plist(String path, String key) =>
    RegExp('<key>$key</key>\\s*<string>([^<]*)</string>')
        .firstMatch(_read(path))
        ?.group(1);

// Le nom que l'utilisateur (et un lecteur d'écran) lit sous l'icône, dans la
// barre de titre et dans la liste des apps.
void main() {
  test('should show its name on Android', () {
    expect(
      _read('android/app/src/main/AndroidManifest.xml'),
      contains('android:label="$_name"'),
    );
  });

  test('should show its name on iOS and macOS', () {
    expect(_plist('ios/Runner/Info.plist', 'CFBundleDisplayName'), _name);
    expect(_plist('macos/Runner/Info.plist', 'CFBundleDisplayName'), _name);
  });

  test('should show its name on Windows and Linux', () {
    expect(_read('windows/runner/main.cpp'), contains('Create(L"$_name"'));
    expect(
      _read('linux/runner/my_application.cc'),
      contains('gtk_window_set_title(window, "$_name")'),
    );
  });

  // `path_provider` range les données sous ce nom : le changer ferait perdre
  // à chacun ses données locales.
  test('should keep the name of the data folder on Windows', () {
    expect(
      _read('windows/runner/Runner.rc'),
      contains('VALUE "ProductName", "ytmusic_client"'),
    );
  });
}
