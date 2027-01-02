import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';

/// `Lyrics` du contrat (docs/api/openapi.json), reçues du serveur ou relues
/// dans la base locale ; `null` s'il n'est pas respecté.
Lyrics? lyricsFrom(Object? body) {
  if (body
      case {'lines': final List<Object?> raw, 'source': final String? source}
      when raw.isNotEmpty) {
    final lines = [
      for (final line in raw)
        if (line case {'text': final String text})
          LyricsLine(text, start: _startOf(line)),
    ];
    if (lines.length == raw.length) {
      return Lyrics(
        lines: _inOrder(lines)
            ? lines
            : [for (final line in lines) LyricsLine(line.text)],
        source: source,
      );
    }
  }
  return null;
}

/// [lyrics] au même format.
Map<String, Object?> jsonOf(Lyrics lyrics) => {
  'lines': [
    for (final LyricsLine(:text, :start) in lyrics.lines)
      {'text': text, 'startMilliseconds': start?.inMilliseconds},
  ],
  'source': lyrics.source,
};

Duration? _startOf(Map<Object?, Object?> line) => switch (line) {
  {'startMilliseconds': final int start} when start >= 0 => Duration(
    milliseconds: start,
  ),
  _ => null,
};

/// Toutes minutées, chacune après la précédente ?
bool _inOrder(List<LyricsLine> lines) {
  var before = Duration.zero;
  for (final LyricsLine(:start) in lines) {
    if (start == null || start < before) return false;
    before = start;
  }
  return true;
}
