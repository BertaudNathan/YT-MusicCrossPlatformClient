import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/sign_in_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/sign_in_page.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../application/auth_fakes.dart';

final class _FixedSignInController extends SignInController {
  new(this._initial);

  final SignInState _initial;
  int restarts = 0;

  @override
  SignInState build() => _initial;

  @override
  void restart() => restarts++;
}

final class _Page {
  final opened = <Uri>[];
  final copied = <String>[];
  late _FixedSignInController controller;

  Future<void> pump(WidgetTester tester, SignInState state) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add(
            (call.arguments as Map<Object?, Object?>)['text']! as String,
          );
        }
        return null;
      },
    );
    controller = _FixedSignInController(state);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          signInControllerProvider.overrideWith(() => controller),
          urlOpenerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SignInPage(),
        ),
      ),
    );
    await tester.pump();
  }
}

final _waiting = SignInWaiting(testAuthorization);

Future<void> _expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  group('SignInPage with a code', () {
    testWidgets(
      'should display the code large and spell it for screen readers',
      (tester) async {
        await _Page().pump(tester, _waiting);

        expect(find.text('ABCD-EFGH'), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp('A B C D - E F G H')),
          findsOneWidget,
        );
      },
    );

    testWidgets('should show when the code expires', (tester) async {
      await _Page().pump(tester, _waiting);

      final expiry = testAuthorization.expiresAt.toLocal();
      final time = '${expiry.hour}:${expiry.minute.toString().padLeft(2, '0')}';
      expect(find.textContaining(time), findsOneWidget);
    });

    testWidgets('should open the Google page once the code is shown', (
      tester,
    ) async {
      final page = _Page();

      await page.pump(tester, _waiting);

      expect(page.opened, [Uri.parse('https://www.google.com/device')]);
    });

    testWidgets('should reopen the Google page on demand', (tester) async {
      final page = _Page();
      await page.pump(tester, _waiting);

      await tester.tap(find.text('Open the Google page'));

      expect(page.opened, hasLength(2));
    });

    testWidgets('should copy the code and confirm it', (tester) async {
      final page = _Page();
      page.copied.clear();
      await page.pump(tester, _waiting);

      await tester.tap(find.text('Copy the code'));
      await tester.pump();

      expect(page.copied, ['ABCD-EFGH', 'ABCD-EFGH']);
      expect(find.text('Code copied'), findsOneWidget);
    });
    testWidgets('should request a new code on demand', (tester) async {
      final page = _Page();
      await page.pump(tester, _waiting);

      await tester.tap(find.text('Get a new code'));

      expect(page.controller.restarts, 1);
    });

    testWidgets('should meet accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _Page().pump(tester, _waiting);

      await _expectAccessible(tester);
      handle.dispose();
    });
  });

  group('SignInPage after a failure', () {
    for (final (failure, message) in [
      (SignInFailure.network, 'No connection'),
      (SignInFailure.expired, 'The code has expired'),
      (SignInFailure.denied, 'Access was refused'),
      (SignInFailure.noChannel, 'no YouTube channel'),
      (SignInFailure.unavailable, 'temporarily unavailable'),
      (SignInFailure.storage, 'could not be saved'),
      (SignInFailure.unexpected, 'Something went wrong'),
    ]) {
      testWidgets('should explain ${failure.code}', (tester) async {
        await _Page().pump(tester, SignInFailed(failure));

        expect(find.textContaining(message), findsOneWidget);
      });
    }

    testWidgets('should offer a new code', (tester) async {
      final page = _Page();
      await page.pump(tester, const SignInFailed(SignInFailure.expired));

      await tester.tap(find.text('Get a new code'));

      expect(page.controller.restarts, 1);
    });

    testWidgets('should meet accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _Page().pump(tester, const SignInFailed(SignInFailure.network));

      await _expectAccessible(tester);
      handle.dispose();
    });
  });

  testWidgets('should show progress while the code is requested', (
    tester,
  ) async {
    await _Page().pump(tester, const SignInLoading());

    expect(find.bySemanticsLabel('Getting a sign-in code'), findsOneWidget);
  });
}
