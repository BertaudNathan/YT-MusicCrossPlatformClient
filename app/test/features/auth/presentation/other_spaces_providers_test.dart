import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/presentation/other_spaces_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/stats/domain/listening_retention.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';

import '../../player/presentation/player_harness.dart';
import '../application/space_fakes.dart';

/// Compte connecté par [PlayerDoubles].
final SpaceId _mine = fakeSpaceOf(
  AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
).id;
final SpaceId _other = fakeSpaceOf(otherAccount.id).id;

void main() {
  late FakeAccountSpaces spaces;
  late FakeSpaceFiles files;
  late ProviderContainer container;

  Future<void> signIn({bool opens = true}) async {
    spaces = FakeAccountSpaces();
    files = FakeSpaceFiles()
      ..sizes[_mine] = 10
      ..sizes[_other] = 10
      ..usedAt[_other] = DateTime.utc(2001);
    final db = SpaceDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    container = ProviderContainer(
      overrides: [
        ...PlayerDoubles().overrides,
        openSpaceProvider.overrideWith((ref) => opens ? Success(db) : null),
        accountSpacesProvider.overrideWithValue(spaces),
        spaceFilesProvider.overrideWithValue(files),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(unusedSpacesPurgeProvider, (_, _) {})
      ..listen(listeningRecorderProvider, (_, _) {});
    await pumpEventQueue();
  }

  test('should erase the unused spaces once signed in', () async {
    await signIn();

    expect(files.sizes.keys, [_mine]);
  });

  test('should erase nothing while no space is open', () async {
    await signIn(opens: false);

    expect(files.sizes.keys, [_mine, _other]);
  });

  test('should know how long to keep the space, even once closed', () async {
    await signIn();
    expect(spaces.years, {_mine: 2});

    await container.read(keepListeningProvider)(ListeningRetention.fiveYears);
    await pumpEventQueue();

    expect(spaces.years, {_mine: 5});
  });
}
