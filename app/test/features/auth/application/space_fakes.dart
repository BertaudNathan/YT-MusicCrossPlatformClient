import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/account_spaces.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/domain/space_files.dart';
import 'package:ytmusic_client/features/auth/infrastructure/space_database_opener.dart';

/// Doubles des espaces de compte partagés par les tests de la feature auth.

/// Espace factice de [account] : id et clé dérivés de son dernier caractère.
AccountSpace fakeSpaceOf(AccountId account) {
  final byte = account.value.codeUnits.last;
  return AccountSpace(
    id: SpaceId.create(byte.toRadixString(16).padLeft(2, '0') * 32)
        .fold((v) => v, (f) => throw StateError(f.code)),
    key: SpaceKey.create(List<int>.filled(32, byte))
        .fold((v) => v, (f) => throw StateError(f.code)),
  );
}

/// Espaces factices, qui notent les clés oubliées dans [journal].
final class FakeAccountSpaces implements AccountSpaces {
  new([List<String>? journal]) : journal = journal ?? [];

  final List<String> journal;
  SpaceFailure? failure;
  final forgotten = <SpaceId>[];

  /// Durées de conservation notées.
  final years = <SpaceId, int>{};

  @override
  Future<Result<AccountSpace, SpaceFailure>> spaceOf(AccountId account) async {
    if (failure case final failure?) return Err(failure);
    return Success(fakeSpaceOf(account));
  }

  @override
  Future<Result<SpaceId, SpaceFailure>> forget(SpaceId id) async {
    journal.add('forget');
    if (failure case final failure?) return Err(failure);
    forgotten.add(id);
    years[id] = 0;
    return Success(id);
  }

  @override
  Future<void> release(SpaceId id) async => years.remove(id);

  @override
  Future<int?> keptYears(SpaceId id) async => years[id];

  @override
  Future<void> keepFor(SpaceId id, int years) async => this.years[id] = years;
}

/// Fichiers d'espaces factices : une taille par espace, notée dans [journal]
/// à la suppression.
final class FakeSpaceFiles implements SpaceFiles {
  new([List<String>? journal]) : journal = journal ?? [];

  final List<String> journal;
  final sizes = <SpaceId, int>{};

  /// Dernières utilisations ; par défaut, en 2026.
  final usedAt = <SpaceId, DateTime>{};
  bool unsupported = false;
  SpaceFailure? failure;

  @override
  Future<List<StoredSpace>> list() async => [
    for (final id in sizes.keys)
      (id: id, lastUsedAt: usedAt[id] ?? DateTime.utc(2026)),
  ];

  @override
  Future<int?> sizeOf(SpaceId id) async => unsupported ? null : sizes[id] ?? 0;

  @override
  Future<Result<SpaceId, SpaceFailure>> delete(SpaceId id) async {
    journal.add('delete');
    if (failure case final failure?) return Err(failure);
    sizes.remove(id);
    return Success(id);
  }
}

/// Aucune base d'espace : pour les tests qui n'en ont pas besoin.
final class NoSpaceDatabase implements SpaceDatabaseOpener {
  const new();

  @override
  Future<Result<SpaceDatabase, SpaceFailure>> open(AccountSpace space) async =>
      const Err(SpaceFailure.unsupported);
}
