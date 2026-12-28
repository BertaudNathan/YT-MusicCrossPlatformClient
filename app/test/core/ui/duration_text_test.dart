import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/duration_text.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

Future<AppLocalizations> _l10n(String language) =>
    AppLocalizations.delegate.load(Locale(language));

void main() {
  for (final (duration, text) in [
    (const Duration(minutes: 5, seconds: 38), '5:38'),
    (const Duration(seconds: 7), '0:07'),
    (const Duration(minutes: 72, seconds: 1), '72:01'),
  ]) {
    test('should write $duration as $text', () async {
      expect(durationText(duration, await _l10n('en')), text);
      expect(durationText(duration, await _l10n('fr')), text);
    });
  }
}
