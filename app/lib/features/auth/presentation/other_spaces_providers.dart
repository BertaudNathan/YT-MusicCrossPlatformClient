import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/application/other_spaces.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';

/// Espaces des autres sessions de l'appareil (US-PRIVACY-07).
final FutureProvider<List<LockedSpace>> otherSpacesProvider =
    FutureProvider.autoDispose<List<LockedSpace>>((ref) {
      ref.watch(readySpaceProvider);
      return ListOtherSpaces(
        ref.watch(accountSpacesProvider),
        ref.watch(spaceFilesProvider),
        () => _currentAccount(ref),
      )();
    });

/// Suppression de l'espace d'une autre session.
final eraseOtherSpaceProvider = Provider<EraseOtherSpace>(
  (ref) => EraseOtherSpace(
    ref.watch(accountSpacesProvider),
    ref.watch(spaceFilesProvider),
    () => _currentAccount(ref),
  ),
);

/// Supprime les espaces qui ne servent plus, une fois celui du compte
/// connecté ouvert.
final unusedSpacesPurgeProvider = Provider<void>((ref) {
  if (ref.watch(readySpaceProvider).db == null) return;
  final purge = PurgeUnusedSpaces(
    ref.watch(accountSpacesProvider),
    ref.watch(spaceFilesProvider),
    ref.watch(eraseOtherSpaceProvider),
  );
  unawaited(purge(ref.watch(clockProvider).now()));
});

/// Note combien d'années garder l'espace du compte connecté s'il n'est plus
/// rouvert : à ce moment-là, sa base ne pourra pas être lue.
typedef KeepSpaceFor = Future<void> Function(int years);

final keepSpaceForProvider = Provider<KeepSpaceFor>((ref) {
  final account = ref.watch(readySpaceProvider).account;
  final spaces = ref.watch(accountSpacesProvider);
  return (years) async {
    if (account == null) return;
    final space = await spaces.spaceOf(account);
    await space.fold((space) => spaces.keepFor(space.id, years), (_) async {});
  };
});

AccountId? _currentAccount(Ref ref) {
  if (!ref.mounted) return null;
  final state = ref.read(authStateProvider);
  return state is Authenticated ? state.account.id : null;
}
