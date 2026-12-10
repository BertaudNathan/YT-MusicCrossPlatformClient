import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/infrastructure/native_space_database_opener.dart';
import 'package:ytmusic_client/features/auth/infrastructure/space_database_opener.dart';

/// Bases dans le dossier privé de l'app (« support », exclu des documents de
/// l'utilisateur).
SpaceDatabaseOpener platformSpaceDatabaseOpener(Clock clock) =>
    _AppSupportOpener(clock);

final class _AppSupportOpener implements SpaceDatabaseOpener {
  const new(this._clock);

  final Clock _clock;

  @override
  Future<Result<SpaceDatabase, SpaceFailure>> open(AccountSpace space) async {
    final Directory root;
    try {
      root = await getApplicationSupportDirectory();
    } on Exception {
      return const Err(SpaceFailure.storage);
    }
    return await NativeSpaceDatabaseOpener(
      root: root,
      clock: _clock,
    ).open(space);
  }
}
