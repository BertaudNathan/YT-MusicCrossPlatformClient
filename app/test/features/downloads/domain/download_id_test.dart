import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';

void main() {
  test('should accept a YouTube video id', () {
    final id = DownloadId.create('5NV6Rdv1a3I').fold((id) => id, (_) => null);

    expect(id?.value, '5NV6Rdv1a3I');
  });

  test('should refuse anything that could leave the downloads folder', () {
    for (final raw in ['', '../../etc', '5NV6Rdv1a3', '5NV6Rdv1a3/', r'a\b']) {
      expect(
        DownloadId.create(raw).fold((_) => null, (f) => f.code),
        'download_invalid_track',
        reason: raw,
      );
    }
  });

  test('should name files apart when ids differ only by case', () {
    // Windows et macOS confondent majuscules et minuscules.
    final names = {
      for (final raw in ['aaaaaaaaaaa', 'AAAAAAAAAAA', 'aAaaaaaaaaa'])
        DownloadId.create(raw)
            .fold((id) => id.fileName, (_) => '')
            .toLowerCase(),
    };

    expect(names, hasLength(3));
  });
}
