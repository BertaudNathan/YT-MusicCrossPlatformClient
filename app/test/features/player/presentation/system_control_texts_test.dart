import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/player/presentation/system_control_texts.dart';

void main() {
  test('should speak the language of the device', () {
    final texts = systemControlTextsFor(const [Locale('fr', 'FR')]);

    expect(texts.previous, 'Titre précédent');
    expect(texts.pause, 'Mettre en pause');
    expect(texts.like, "J'aime");
    expect(texts.shuffle, 'Lecture aléatoire');
    expect(texts.channel, 'Lecture');
  });

  test('should fall back to English for other languages', () {
    final texts = systemControlTextsFor(const [Locale('de')]);

    expect(texts.next, 'Next track');
    expect(texts.play, 'Play');
    expect(texts.like, 'Like');
    expect(texts.channel, 'Playback');
  });
}
