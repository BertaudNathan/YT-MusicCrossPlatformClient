import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/routing/auth_redirect.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

String? _redirect(AuthState state, String location) =>
    authRedirect(state, Uri.parse(location));

void main() {
  group('authRedirect when signed out', () {
    for (final state in [const Unauthenticated(), SessionExpired(_account)]) {
      test(
        'should send ${state.runtimeType} to sign-in, keeping the route',
        () {
          expect(_redirect(state, '/home'), '/?from=%2Fhome');
        },
      );
    }

    test('should send a deep link to the search to sign-in', () {
      expect(_redirect(const Unauthenticated(), '/search'), '/?from=%2Fsearch');
    });

    test('should keep the query of the requested route', () {
      expect(
        _redirect(const Unauthenticated(), '/home?tab=2'),
        '/?from=%2Fhome%3Ftab%3D2',
      );
    });

    test('should stay on the sign-in page', () {
      expect(_redirect(const Unauthenticated(), '/'), isNull);
    });

    test('should leave the starting page and keep the requested route', () {
      expect(
        _redirect(const Unauthenticated(), '/starting?from=%2Fhome'),
        '/?from=%2Fhome',
      );
    });

    test('should allow the code sign-in page', () {
      expect(
        _redirect(const Unauthenticated(), '/sign-in?from=%2Fhome'),
        isNull,
      );
    });

    test('should allow the code sign-in page after expiry', () {
      expect(_redirect(SessionExpired(_account), '/sign-in'), isNull);
    });
  });

  group('authRedirect while the session is being restored', () {
    test('should show the starting page instead of the sign-in page', () {
      expect(_redirect(const Unknown(), '/'), '/starting');
    });

    test('should show the starting page and keep the requested route', () {
      expect(_redirect(const Unknown(), '/home'), '/starting?from=%2Fhome');
    });

    test('should stay on the starting page', () {
      expect(_redirect(const Unknown(), '/starting'), isNull);
    });

    test('should leave the code sign-in page for the starting page', () {
      expect(
        _redirect(const Unknown(), '/sign-in?from=%2Fhome'),
        '/starting?from=%2Fhome',
      );
    });
  });

  group('signInLocation', () {
    test('should carry the requested route to the code sign-in page', () {
      expect(
        signInLocation(Uri.parse('/?from=%2Flibrary')),
        '/sign-in?from=%2Flibrary',
      );
    });

    test('should drop an unsafe requested route', () {
      expect(
        signInLocation(Uri.parse('/?from=https://evil.example')),
        '/sign-in',
      );
    });
  });

  group('authRedirect when signed in', () {
    final state = Authenticated(_account);

    test('should leave the code sign-in page for the requested route', () {
      expect(_redirect(state, '/sign-in?from=%2Flibrary'), '/library');
    });

    test('should allow content routes', () {
      expect(_redirect(state, '/home'), isNull);
    });

    test('should leave the sign-in page for the home page', () {
      expect(_redirect(state, '/'), '/home');
    });

    test('should reopen the route requested before signing in', () {
      expect(
        _redirect(state, '/?from=%2Flibrary%3Fsort%3Dname'),
        '/library?sort=name',
      );
    });

    test('should reopen the requested route from the starting page', () {
      expect(_redirect(state, '/starting?from=%2Flibrary'), '/library');
    });

    for (final from in [
      'https://evil.example',
      '//evil.example',
      'library',
      '/starting',
      '/',
      '',
    ]) {
      test('should ignore the unsafe requested route "$from"', () {
        final location = Uri(path: '/', queryParameters: {'from': from});

        expect(authRedirect(state, location), '/home');
      });
    }
  });

  group('authRedirect on legal pages', () {
    final states = [
      const Unknown(),
      const Unauthenticated(),
      SessionExpired(_account),
      Authenticated(_account),
    ];
    for (final state in states) {
      for (final page in [
        '/legal/privacy',
        '/legal/notice',
        '/legal/accessibility',
      ]) {
        test('should open $page to ${state.runtimeType}', () {
          expect(_redirect(state, page), isNull);
        });
      }
    }

    test('should not open an unknown legal page without an account', () {
      expect(
        _redirect(const Unauthenticated(), '/legal/other'),
        '/?from=%2Flegal%2Fother',
      );
    });
  });
}
