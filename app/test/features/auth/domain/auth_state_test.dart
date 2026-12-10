import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

void main() {
  group('AuthState.canAccessContent', () {
    test('should be true only when authenticated', () {
      expect(Authenticated(_account).canAccessContent, isTrue);
    });

    test('should be false while the session is not yet restored', () {
      expect(const Unknown().canAccessContent, isFalse);
    });

    test('should be false when unauthenticated', () {
      expect(const Unauthenticated().canAccessContent, isFalse);
    });

    test('should be false when the session has expired', () {
      expect(SessionExpired(_account).canAccessContent, isFalse);
    });
  });

  group('AuthState value semantics', () {
    test('should be equal when states and accounts are equal', () {
      expect(Authenticated(_account), Authenticated(_account));
      expect(SessionExpired(_account), SessionExpired(_account));
    });

    test('should be equal when two non-const states have no account', () {
      // Instances non const : l'égalité ne doit pas reposer sur l'identité.
      // ignore: prefer_const_constructors, teste l'égalité hors canonicalisation
      expect(Unknown(), Unknown());
      // ignore: prefer_const_constructors, teste l'égalité hors canonicalisation
      expect(Unauthenticated(), Unauthenticated());
      // ignore: prefer_const_constructors, teste l'égalité hors canonicalisation
      expect(Unknown().hashCode, Unknown().hashCode);
      // ignore: prefer_const_constructors, teste l'égalité hors canonicalisation
      expect(Unauthenticated().hashCode, Unauthenticated().hashCode);
    });

    test('should differ when states without account differ', () {
      expect(const Unknown(), isNot(const Unauthenticated()));
    });

    test('should differ when the state differs for the same account', () {
      expect(Authenticated(_account), isNot(SessionExpired(_account)));
    });

    test('should share hash codes when equal', () {
      expect(
        Authenticated(_account).hashCode,
        Authenticated(_account).hashCode,
      );
      expect(
        SessionExpired(_account).hashCode,
        SessionExpired(_account).hashCode,
      );
    });
  });
}
