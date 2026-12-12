import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';

void main() {
  group('AudioQuality', () {
    test('should read each saved quality back', () {
      for (final quality in AudioQuality.values) {
        expect(AudioQuality.parse(quality.name), quality);
      }
    });

    test('should refuse an unknown quality', () {
      expect(AudioQuality.parse('lossless'), isNull);
    });
  });

  group('AudioQualityChoices', () {
    test('should save data on mobile networks by default', () {
      const choices = AudioQualityChoices();

      expect(choices.unmetered, AudioQuality.high);
      expect(choices.mobile, AudioQuality.normal);
    });

    test('should give the quality chosen for the network', () {
      const choices = AudioQualityChoices(
        unmetered: AudioQuality.normal,
        mobile: AudioQuality.low,
      );

      expect(choices.on(NetworkKind.unmetered), AudioQuality.normal);
      expect(choices.on(NetworkKind.mobile), AudioQuality.low);
    });

    test('should change one network at a time', () {
      const choices = AudioQualityChoices();

      expect(
        choices.withMobile(AudioQuality.low),
        const AudioQualityChoices(mobile: AudioQuality.low),
      );
      expect(
        choices.withUnmetered(AudioQuality.low),
        const AudioQualityChoices(unmetered: AudioQuality.low),
      );
    });
  });
}
