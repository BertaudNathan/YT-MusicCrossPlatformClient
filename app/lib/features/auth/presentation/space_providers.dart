import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_spaces.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/infrastructure/platform_space_database_opener.dart';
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
    ref.onDispose(db.close);
  }
  return opened;
});

Account? _signedInAccount(AuthState state) =>
    state is Authenticated ? state.account : null;
