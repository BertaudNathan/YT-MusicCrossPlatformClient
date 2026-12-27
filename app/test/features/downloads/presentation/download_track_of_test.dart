import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_track_of.dart';

import '../download_samples.dart';

void main() {
  test('should keep everything a downloaded track shows', () {
    final result = resultOfDownload(getLucky);

    expect(result?.id.value, '5NV6Rdv1a3I');
    expect(result?.artists.single.artwork, isNotNull);
    final again = downloadTrackOf(result!);
    expect(again?.id, getLucky.id);
    expect(again?.title, getLucky.title);
    expect(again?.album, getLucky.album);
    expect(again?.duration, getLucky.duration);
    expect(again?.images, getLucky.images);
  });
}
