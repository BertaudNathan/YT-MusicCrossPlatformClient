import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/application/erase_account_space.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/account_spaces.dart';
import 'package:ytmusic_client/features/auth/domain/space_files.dart';

/// Compte connecté au moment de l'appel, `null` s'il n'y en a pas. Relu à
/// chaque fois : son espace ne doit jamais être pris pour celui d'un autre.
typedef CurrentAccount = AccountId? Function();

/// Espace verrouillé d'une autre session : rien ne dit de quel compte.
typedef LockedSpace = ({SpaceId id, DateTime lastUsedAt, int bytes});

/// Espaces des autres sessions de l'appareil (US-PRIVACY-07), le dernier
/// utilisé d'abord ; aucun si celui du compte connecté n'est pas reconnu.
final class ListOtherSpaces {
  const new(this._spaces, this._files, this._current);

  final AccountSpaces _spaces;
  final SpaceFiles _files;
  final CurrentAccount _current;

  Future<List<LockedSpace>> call() async {
    final mine = await _idInUse(_spaces, _current);
    if (mine == null) return const [];
    return [
      for (final space in await _files.list())
        if (space.id != mine)
          (
            id: space.id,
            lastUsedAt: space.lastUsedAt,
            bytes: await _files.sizeOf(space.id) ?? 0,
          ),
    ]..sort((a, b) => b.lastUsedAt.compareTo(a.lastUsedAt));
  }
}

/// Supprime l'espace d'une autre session ; rend `false` s'il en reste
/// quelque chose, ou si c'est celui du compte connecté.
final class EraseOtherSpace {
  const new(this._spaces, this._files, this._current);

  final AccountSpaces _spaces;
  final SpaceFiles _files;
  final CurrentAccount _current;

  Future<bool> call(SpaceId id) async {
    final mine = await _idInUse(_spaces, _current);
    if (mine == null || mine == id) return false;
    final erased = await eraseSpace(_spaces, _files, id);
    return erased is Success;
  }
}

/// Supprime les espaces des autres sessions qui n'ont pas été rouverts
/// pendant la durée de conservation choisie par leur compte (auth.md).
final class PurgeUnusedSpaces {
  const new(this._spaces, this._files, this._erase);

  /// Quand la durée n'est pas connue, la plus longue qui se choisit : rien
  /// n'est supprimé trop tôt.
  static const longestYears = 5;

  final AccountSpaces _spaces;
  final SpaceFiles _files;
  final EraseOtherSpace _erase;

  /// Un échec attend la prochaine fois.
  Future<void> call(DateTime now) async {
    for (final space in await _files.list()) {
      final years = await _spaces.keptYears(space.id) ?? longestYears;
      final used = space.lastUsedAt.toUtc();
      final end = used.copyWith(year: used.year + years);
      if (end.isBefore(now)) await _erase(space.id);
    }
  }
}

Future<SpaceId?> _idInUse(AccountSpaces spaces, CurrentAccount current) async {
  final account = current();
  if (account == null) return null;
  final space = await spaces.spaceOf(account);
  return space.fold<SpaceId?>((space) => space.id, (_) => null);
}
