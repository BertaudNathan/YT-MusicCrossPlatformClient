import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/download_settings.dart';

void main() {
  test('should download on Wi-Fi only, in high quality, by default', () {
    const settings = DownloadSettings();

    expect((settings.wifiOnly, settings.quality), (true, AudioQuality.high));
  });

  test('should change one choice and keep the other', () {
    const settings = DownloadSettings();

    expect(
      settings.withWifiOnly(only: false),
      const DownloadSettings(wifiOnly: false),
    );
    expect(
      settings.withQuality(AudioQuality.low),
      const DownloadSettings(quality: AudioQuality.low),
    );
    expect(settings.lyrics, isTrue);
    expect(
      settings.withLyrics(on: false),
      const DownloadSettings(lyrics: false),
    );
    expect(
      const DownloadSettings().hashCode,
      const DownloadSettings().hashCode,
    );
  });
}
