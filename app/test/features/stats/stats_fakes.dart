import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_export.dart';
import 'package:ytmusic_client/features/stats/domain/listening_ids.dart';
import 'package:ytmusic_client/features/stats/domain/listening_retention.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';
import 'package:ytmusic_client/features/stats/domain/listening_store.dart';

/// Écoute de test, commencée à [startedAt] (UTC).
ListeningEvent listeningOf(
  int number, {
  required DateTime startedAt,
  Duration utcOffset = Duration.zero,
  Duration listened = const Duration(minutes: 3),
}) => ListeningEvent(
  id: eventIdOf(number),
  track: ListenedTrack(
    id: ListenedTrackId.create('5NV6Rdv1a3I')
        .fold((id) => id, (f) => throw StateError(f.code)),
    title: 'Get Lucky',
    artists: const [Credit('Daft Punk', pageId: 'UCRr1xG_2WIDs18a6cIiCxeA')],
  ),
  startedAt: startedAt,
  utcOffset: utcOffset,
  listened: listened,
  qualified: true,
);

/// Identifiant d'écoute de test, un UUID v4 par [number].
ListeningEventId eventIdOf(int number) => ListeningEventId.create(
  '00000000-0000-4000-8000-${'$number'.padLeft(12, '0')}',
).fold((id) => id, (f) => throw StateError(f.code));

/// Heure figée.
final class FixedClock implements Clock {
  new(this.time);

  final DateTime time;

  @override
  DateTime now() => time;
}

/// Choix d'enregistrer ou non, gardé en mémoire.
final class FakeListeningConsentStore implements ListeningConsentStore {
  new([this.allowed]);

  bool? allowed;
  bool broken = false;

  @override
  Future<bool?> load() async {
    if (broken) throw StateError('closed');
    return allowed;
  }

  @override
  Future<void> save({required bool allowed}) async {
    if (broken) throw StateError('closed');
    this.allowed = allowed;
  }
}

/// Durée de conservation, gardée en mémoire.
final class FakeListeningRetentionStore implements ListeningRetentionStore {
  new([this.kept = ListeningRetention.standard]);

  ListeningRetention kept;
  bool broken = false;

  @override
  Future<ListeningRetention> load() async {
    if (broken) throw StateError('closed');
    return kept;
  }

  @override
  Future<void> save(ListeningRetention retention) async {
    if (broken) throw StateError('closed');
    kept = retention;
  }
}

/// Garde les fichiers exportés au lieu de les écrire.
final class FakeExportFileSaver implements ExportFileSaver {
  final saved = <ExportFile>[];
  final titles = <String>[];

  /// `false` : l'utilisateur renonce.
  bool answer = true;
  bool broken = false;

  @override
  Future<bool> save(ExportFile file, {required String title}) async {
    titles.add(title);
    if (broken) throw StateError('disk full');
    if (answer) saved.add(file);
    return answer;
  }
}

/// Historique dont la base est fermée : rien ne se lit ni ne se supprime.
final class ClosedListeningStore extends Fake implements ListeningStore {
  @override
  Stream<List<int>> watchYears() => Stream.error(StateError('closed'));

  @override
  Future<void> erase(ListeningScope scope) async => throw StateError('closed');
}
