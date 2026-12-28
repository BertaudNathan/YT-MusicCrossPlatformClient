import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';
import 'package:ytmusic_client/features/player/domain/resume_point.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

const _version = 1;

/// [point] en JSON : les titres de la file avec ce que le lecteur affiche,
/// jamais d'adresse de flux (elles expirent ; offline.md).
Map<String, Object?> resumePointToJson(ResumePoint point) {
  final queue = point.queue;
  return {
    'version': _version,
    'index': queue.index,
    'repeat': queue.repeat.name,
    'positionMs': point.position.inMilliseconds,
    'entries': [for (final entry in queue.entries) _entryToJson(entry)],
    'original': queue.original?.map((entry) => entry.key).toList(),
  };
}

/// Point relu et revalidé, ou `null` s'il est illisible : on ne reprend
/// alors rien plutôt que de risquer une file fausse.
ResumePoint? resumePointFromJson(Object? json) {
  if (json is! Map<String, Object?> || json['version'] != _version) return null;
  final index = json['index'];
  final position = json['positionMs'];
  final repeat = _repeatOf(json['repeat']);
  final entries = _entriesOf(json['entries']);
  if (index is! int || position is! int || position < 0) return null;
  if (repeat == null || entries == null) return null;
  final (:valid, :original) = _originalOf(json['original'], entries);
  if (!valid) return null;
  final queue = restorePlaybackQueue(
    entries: entries,
    index: index,
    original: original,
    repeat: repeat,
  );
  if (queue == null) return null;
  return ResumePoint(
    queue: queue,
    position: Duration(milliseconds: position),
  );
}

Map<String, Object?> _entryToJson(QueueEntry entry) {
  final track = entry.track;
  return {
    'key': entry.key,
    'id': track.id.value,
    'title': track.title,
    'artists': [for (final artist in track.artists) _creditToJson(artist)],
    'album': ?_creditToJson(track.album),
    'artwork': ?track.artwork?.toString(),
    'durationMs': ?track.duration?.inMilliseconds,
  };
}

PlaybackRepeat? _repeatOf(Object? raw) {
  for (final mode in PlaybackRepeat.values) {
    if (mode.name == raw) return mode;
  }
  return null;
}

List<QueueEntry>? _entriesOf(Object? raw) {
  if (raw is! List<Object?>) return null;
  final entries = <QueueEntry>[];
  for (final item in raw) {
    final entry = item is Map<String, Object?> ? _entryOf(item) : null;
    if (entry == null) return null;
    entries.add(entry);
  }
  return entries;
}

QueueEntry? _entryOf(Map<String, Object?> raw) {
  final key = raw['key'];
  final title = raw['title'];
  final artists = _creditsOf(raw['artists']);
  final duration = raw['durationMs'];
  final id = _trackIdOf(raw['id']);
  if (key is! int || title is! String || artists == null || id == null) {
    return null;
  }
  if (duration != null && (duration is! int || duration < 0)) return null;
  final track = QueuedTrack(
    id: id,
    title: title,
    artists: artists,
    album: _creditOf(raw['album']),
    artwork: ArtworkUrl.parse(_textOf(raw['artwork']))?.uri,
    duration: duration is int ? Duration(milliseconds: duration) : null,
  );
  return QueueEntry(key: key, track: track);
}

TrackId? _trackIdOf(Object? raw) =>
    raw is String ? TrackId.create(raw).fold((id) => id, (_) => null) : null;

Map<String, Object?>? _creditToJson(Credit? credit) => credit == null
    ? null
    : {
        'name': credit.name,
        'pageId': ?credit.pageId,
        'artwork': ?credit.artwork?.uri.toString(),
      };

/// Artistes relus ; les points d'avant les liens vers les pages n'ont que
/// leurs noms.
List<Credit>? _creditsOf(Object? raw) {
  if (raw is! List<Object?>) return null;
  final credits = [
    for (final item in raw)
      if (item is String) Credit(item) else _creditOf(item),
  ];
  if (credits.any((credit) => credit == null)) return null;
  return List.unmodifiable(credits.cast<Credit>());
}

/// Identifiant de page gardé tel quel : la route qui l'ouvre le revalide ; la
/// photo est revalidée.
Credit? _creditOf(Object? raw) => switch (raw) {
  {'name': final String name} => Credit(
    name,
    pageId: switch (raw['pageId']) {
      final String id => id,
      _ => null,
    },
    artwork: switch (raw['artwork']) {
      final String url => ArtworkUrl.parse(url),
      _ => null,
    },
  ),
  _ => null,
};

String? _textOf(Object? raw) => raw is String ? raw : null;

/// Ordre d'avant l'aléatoire, donné par les clés des places de [entries] ;
/// `valid` faux si une clé est inconnue.
({bool valid, List<QueueEntry>? original}) _originalOf(
  Object? raw,
  List<QueueEntry> entries,
) {
  if (raw == null) return (valid: true, original: null);
  if (raw is! List<Object?>) return (valid: false, original: null);
  final byKey = {for (final entry in entries) entry.key: entry};
  final ordered = <QueueEntry>[];
  for (final key in raw) {
    final entry = byKey[key];
    if (entry == null) return (valid: false, original: null);
    ordered.add(entry);
  }
  return (valid: true, original: ordered);
}
