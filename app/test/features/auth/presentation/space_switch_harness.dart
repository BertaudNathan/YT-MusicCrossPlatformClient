import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';

import '../../../core/routing/router_harness.dart';

/// Changement de compte dont le nouvel espace ne finit jamais de s'ouvrir :
/// l'espace du premier compte est ouvert, celui du suivant reste en cours
/// d'ouverture.
final class SpaceSwitch {
  /// Base de l'espace du premier compte, fermée à la fin du test.
  /// `withSpaces` faux : aucun espace ne s'ouvre (web, échec d'ouverture).
  new({this.withSpaces = true}) {
    addTearDown(db.close);
  }

  final bool withSpaces;

  final db = SpaceDatabase(NativeDatabase.memory());

  late final List<Future<Result<SpaceDatabase, SpaceFailure>?>> _spaces =
      withSpaces
      ? [
          Future.syncValue(Success<SpaceDatabase, SpaceFailure>(db)),
          Completer<Result<SpaceDatabase, SpaceFailure>?>().future,
        ]
      : [_noSpace, _noSpace];

  static final _noSpace =
      Future<Result<SpaceDatabase, SpaceFailure>?>.syncValue(
        const Err(SpaceFailure.storage),
      );

  /// Premier compte connecté, espace ouvert à chaque changement de compte.
  List<Override> get overrides => [
    authStateProvider.overrideWith(
      () => InitialAuthController(Authenticated(_account('abc', 'Léa'))),
    ),
    openSpaceProvider.overrideWith((ref) {
      ref.watch(authStateProvider);
      return _spaces.removeAt(0);
    }),
  ];

  /// Connecte un autre compte, dont l'espace s'ouvre sans fin.
  void switchAccount(ProviderContainer container) => container
      .read(authStateProvider.notifier)
      .signedIn(_account('def', 'Noé'));
}

Account _account(String id, String name) => Account(
  id: AccountId.create(id).fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create(name)
      .fold((n) => n, (f) => throw StateError(f.code)),
);
