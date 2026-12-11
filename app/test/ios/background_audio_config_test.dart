import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// US-PLAYER-02 : iOS ne garde l'app en vie, écran verrouillé, que si elle
// déclare jouer de l'audio en arrière-plan.
void main() {
  test('should declare background audio', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();

    expect(
      plist,
      matches(
        RegExp(
          r'<key>UIBackgroundModes</key>\s*<array>\s*<string>audio</string>',
        ),
      ),
    );
  });
}
