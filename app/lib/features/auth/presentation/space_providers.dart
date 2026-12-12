import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/account_spaces.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/domain/space_files.dart';
import 'package:ytmusic_client/features/auth/infrastructure/platform_spaces.dart';
import 'package:ytmusic_client/features/auth/infrastructure/secure_account_spaces.dart';
import 'package:ytmusic_client/features/auth/infrastructure/space_database_opener.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';

/// Espaces des comptes de l'appareil : identifiants et clés (ADR 0006).
final accountSpacesProvider = Provider<AccountSpaces>(
  (ref) => const SecureAccountSpaces(FlutterSecureStorage()),
);

/// Ouverture des bases chiffrées, selon la plateforme.
final spaceDatabaseOpenerProvider = Provider<SpaceDatabaseOpener>(
  (ref) => platformSpaceDatabaseOpener(ref.watch(clockProvider)),
);

/// Fichiers des espaces (taille, suppression), selon la plateforme.
final spaceFilesProvider = Provider<SpaceFiles>((ref) => platformSpaceFiles());

/// Base d'espace ouverte en ce moment, que la déconnexion ferme avant d'en
/// effacer le fichier. Ne dépend pas de l'état de connexion, pour que le
/// contrôleur de session puisse la lire.
final class OpenSpaceHolder {
  SpaceDatabase? _current;

  void _release(SpaceDatabase db) {
    if (identical(_current, db)) _current = null;
  }

  /// Ferme la base ouverte, s'il y en a une.
  Future<void> close() async {
    final db = _current;
    _current = null;
    await db?.close();
  }
}

/// Registre de la base d'espace ouverte.
final openSpaceHolderProvider = Provider<OpenSpaceHolder>(
  (ref) => OpenSpaceHolder(),
);

/// Base de l'espace du compte connecté (US-AUTH-07) : ouverte quand la
/// session est `Authenticated`, fermée — l'espace est verrouillé — dès
/// qu'elle ne l'est plus. `null` sans compte connecté.
final openSpaceProvider = FutureProvider<Result<SpaceDatabase, SpaceFailure>?>((
  ref,
) async {
  final account = ref.watch(authStateProvider.select(_signedInAccount));
  if (account == null) return null;
  final space = await ref.read(accountSpacesProvider).spaceOf(account.id);
  final opened = await space.fold(
    (space) => ref.read(spaceDatabaseOpenerProvider).open(space),
    (failure) async => Err<SpaceDatabase, SpaceFailure>(failure),
  );
  if (opened case Success(value: final db)) {
    // Session changée pendant l'ouverture : on referme aussitôt.
    if (!ref.mounted) {
      await db.close();
      return null;
    }
    final holder = ref.read(openSpaceHolderProvider).._current = db;
    ref.onDispose(() {
      holder._release(db);
      unawaited(db.close());
    });
  }
  return opened;
});

/// Espace du compte connecté : son compte, et sa base seulement une fois
/// ouverte (US-AUTH-07).
///
/// `db` est `null` pendant l'ouverture, en cas d'échec ou sans compte
/// connecté : les stockages se replient alors sur la mémoire. Le compte en
/// fait partie pour que chaque changement de compte recrée les stockages,
/// même quand aucun des deux comptes n'a de base (web) : la mémoire d'un
/// compte n'est jamais reprise par le suivant.
typedef ReadySpace = ({AccountId? account, SpaceDatabase? db});

/// [ReadySpace] du compte connecté.
final readySpaceProvider = Provider<ReadySpace>((ref) {
  final account = ref.watch(
    authStateProvider.select((state) => _signedInAccount(state)?.id),
  );
  final space = ref.watch(openSpaceProvider);
  // Pendant un changement de compte, `value` garde l'espace du compte
  // précédent, en train d'être fermé : ses données doivent rester invisibles.
  if (space.isLoading) return (account: account, db: null);
  return (
    account: account,
    db: switch (space.value) {
      Success(value: final db) => db,
      _ => null,
    },
  );
});

Account? _signedInAccount(AuthState state) =>
    state is Authenticated ? state.account : null;
