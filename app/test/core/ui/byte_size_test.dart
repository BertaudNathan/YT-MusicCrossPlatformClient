import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/byte_size.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));

  group('formatByteSize', () {
    final cases = {
      0: '0 B',
      999: '999 B',
      4096: '4.1 kB',
      12500: '12.5 kB',
      999949: '999.9 kB',
      12345678: '12.3 MB',
      1200000000: '1.2 GB',
    };
    for (final MapEntry(key: bytes, value: text) in cases.entries) {
      test('should write $bytes bytes as $text', () {
        expect(formatByteSize(en, bytes), text);
      });
    }

    test('should drop a useless decimal', () {
      expect(formatByteSize(en, 2000000), '2 MB');
    });

    test('should follow the reader language', () {
      expect(formatByteSize(fr, 12500), '12,5 ko');
      expect(formatByteSize(fr, 12345678), '12,3 Mo');
    });
  });
}
