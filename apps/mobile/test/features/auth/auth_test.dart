import 'package:beyond_diary/app/app.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/features/auth/presentation/log_in_page.dart';
import 'package:beyond_diary/features/auth/presentation/sign_up_page.dart';
import 'package:beyond_diary/features/auth/presentation/verify_email_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_api.dart';
import '../../support/harness.dart';

void main() {
  late FakeApi api;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    api = FakeApi();
  });

  Finder button(String label) => find.widgetWithText(AppButton, label);

  Future<void> tap(WidgetTester tester, String label) async {
    if (button(label).evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        button(label),
        100,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(button(label));
    await tester.pumpAndSettle();
    await tester.tap(button(label));
    await tester.pumpAndSettle();
  }

  /// From Profile.
  Future<void> logOut(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
  }

  Future<void> openLogIn(WidgetTester tester) async {
    await pumpApp(tester, api: api, signedIn: false);
    await tap(tester, 'Log in');
    expect(find.byType(LogInPage), findsOneWidget);
  }

  Future<void> fillSignUp(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(0), ' Asha Rao ');
    await tester.enterText(find.byType(TextField).at(1), 'asha@example.com ');
    await tester.enterText(find.byType(TextField).at(2), ' pass word 1');
  }

  Future<void> fillLogIn(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(0), 'asha@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'pass word 1');
  }

  group('sign up', () {
    testWidgets('TC-02: creates the account, then confirms the email', (
      tester,
    ) async {
      api.user['emailVerified'] = false;
      api
        ..on('auth/register', (_) => api.session(status: 201))
        ..on('auth/verify-email', (request) {
          if ((request.body! as Map)['code'] != '123456') {
            return FakeApi.failure(400, 'VALIDATION_ERROR', ['code']);
          }
          api.user['emailVerified'] = true;
          return (204, null);
        });
      await pumpApp(tester, api: api, signedIn: false);
      expect(find.byType(SignUpPage), findsOneWidget);

      await fillSignUp(tester);
      await tap(tester, 'Sign up');
      expect(api.sent('auth/register').single.body, {
        'displayName': 'Asha Rao',
        'email': 'asha@example.com',
        'password': ' pass word 1',
        'timezone': 'Asia/Kolkata',
      });
      expect(find.byType(VerifyEmailPage), findsOneWidget);
      expect(find.textContaining('asha@example.com'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '12');
      await tap(tester, 'Confirm');
      expect(find.text('Enter the 6 digits from the email'), findsOneWidget);
      expect(api.sent('auth/verify-email'), isEmpty);

      await tester.enterText(find.byType(TextField), '99 99-99x9');
      await tap(tester, 'Confirm');
      expect(find.text('The code is wrong or has expired'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '123456');
      await tap(tester, 'Confirm');
      expect(find.byType(VerifyEmailPage), findsNothing);
      expect(find.text('Email confirmed'), findsOneWidget);
      expect(find.text('Hey, Asha!'), findsOneWidget);
    });

    testWidgets('mistakes are explained before anything is sent', (
      tester,
    ) async {
      await pumpApp(tester, api: api, signedIn: false);
      await tester.enterText(find.byType(TextField).at(1), 'asha');
      await tester.enterText(find.byType(TextField).at(2), '1234567');
      await tap(tester, 'Sign up');
      expect(find.text('Enter your name'), findsOneWidget);
      expect(
        find.text('Enter an address like name@example.com'),
        findsOneWidget,
      );
      expect(find.text('Use at least 8 characters'), findsOneWidget);
      expect(api.requests, isEmpty);
    });

    testWidgets('a used email and a lost connection are explained', (
      tester,
    ) async {
      api.on('auth/register', (_) => FakeApi.failure(409, 'CONFLICT'));
      await pumpApp(tester, api: api, signedIn: false);
      await fillSignUp(tester);
      await tap(tester, 'Sign up');
      expect(
        find.text('An account with this email already exists. Log in instead'),
        findsOneWidget,
      );
      expect(find.textContaining('Server text'), findsNothing);

      api.offline = true;
      await tap(tester, 'Sign up');
      expect(
        find.text('Could not connect. Check your internet and try again'),
        findsOneWidget,
      );
      expect(find.text('asha@example.com '), findsOneWidget);
    });

    testWidgets('Later leaves the email unconfirmed; Profile offers it', (
      tester,
    ) async {
      api.user['emailVerified'] = false;
      api
        ..on('auth/register', (_) => api.session(status: 201))
        ..on(
          'auth/verify-email/resend',
          (_) => FakeApi.failure(429, 'RATE_LIMITED'),
        );
      await pumpApp(tester, api: api, signedIn: false);
      await fillSignUp(tester);
      await tap(tester, 'Sign up');
      await tap(tester, 'Send a new code');
      expect(
        find.text('Wait a little before asking for another code'),
        findsOneWidget,
      );
      await tap(tester, 'Later');
      await tester.tap(find.text('Profile').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Confirm email'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm email'));
      await tester.pumpAndSettle();
      expect(find.byType(VerifyEmailPage), findsOneWidget);
      await tap(tester, 'Later');
      expect(find.text('Asha Rao'), findsOneWidget);
    });
  });

  group('log in', () {
    testWidgets('a wrong password is explained, the right one opens Home', (
      tester,
    ) async {
      api.on('auth/login', (_) => FakeApi.failure(401, 'UNAUTHENTICATED'));
      await openLogIn(tester);
      await fillLogIn(tester);
      await tap(tester, 'Log in');
      expect(find.text('Email or password is incorrect'), findsOneWidget);

      api.on('auth/login', (_) => api.session());
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tap(tester, 'Log in');
      expect(find.byType(LogInPage), findsNothing);
      expect(find.text('Hey, Asha!'), findsOneWidget);
    });

    testWidgets('pressing done twice sends one request', (tester) async {
      api.on('auth/login', (_) async {
        await Future<void>.delayed(const Duration(seconds: 1));
        return api.session();
      });
      await openLogIn(tester);
      await fillLogIn(tester);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.descendant(
          of: button('Log in'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await tester.tap(button('Log in'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(api.sent('auth/login'), hasLength(1));
      expect(find.byType(LogInPage), findsNothing);
    });

    testWidgets('Google is ignored while a login is running', (tester) async {
      api
        ..on('auth/login', (_) async {
          await Future<void>.delayed(const Duration(seconds: 1));
          return api.session();
        })
        ..on('auth/google', (_) => api.session());
      await openLogIn(tester);
      await fillLogIn(tester);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byTooltip('Google'));
      await tester.pumpAndSettle();
      expect(api.sent('auth/google'), isEmpty);
      expect(find.byType(LogInPage), findsNothing);
    });

    for (final name in ['Google', 'Apple']) {
      testWidgets('the $name test account opens Home', (tester) async {
        final path = 'auth/${name.toLowerCase()}';
        api.on(path, (_) => api.session());
        await openLogIn(tester);
        expect(find.textContaining('test account'), findsOneWidget);
        await tester.ensureVisible(find.byTooltip(name));
        await tester.tap(find.byTooltip(name));
        await tester.pumpAndSettle();
        expect(api.sent(path).single.body, {
          'idToken': 'mock-${name.toLowerCase()}',
          'timezone': 'Asia/Kolkata',
        });
        expect(find.byType(LogInPage), findsNothing);
      });
    }

    testWidgets('a forgotten password is replaced using a code', (
      tester,
    ) async {
      api
        ..on('auth/forgot-password', (_) => (202, null))
        ..on('auth/reset-password', (request) {
          return (request.body! as Map)['code'] == '123456'
              ? (204, null)
              : FakeApi.failure(400, 'VALIDATION_ERROR', ['code']);
        });
      await openLogIn(tester);
      await tap(tester, 'Forgot password?');
      await tester.enterText(find.byType(TextField), 'asha@example.com');
      await tap(tester, 'Send code');
      await tester.enterText(find.byType(TextField).at(0), '000000');
      await tester.enterText(find.byType(TextField).at(1), 'new password');
      await tap(tester, 'Save new password');
      expect(find.text('The code is wrong or has expired'), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), '123456');
      await tap(tester, 'Save new password');
      expect(api.sent('auth/reset-password').last.body, {
        'email': 'asha@example.com',
        'code': '123456',
        'newPassword': 'new password',
      });
      expect(find.byType(LogInPage), findsOneWidget);
      expect(find.textContaining('Password changed'), findsOneWidget);
    });
  });

  group('session', () {
    testWidgets('logging out closes the diary, also after a restart', (
      tester,
    ) async {
      api.on('auth/logout', (_) => (204, null));
      await pumpApp(tester, api: api);
      await tester.tap(find.text('Profile').last);
      await tester.pumpAndSettle();
      expect(find.text('Asha Rao'), findsOneWidget);
      await logOut(tester);
      expect(find.byType(LogInPage), findsOneWidget);
      expect(api.sent('auth/logout').single.token, 'access-0');

      await pumpApp(tester, api: api, signedIn: null);
      expect(find.byType(SignUpPage), findsOneWidget);
    });

    testWidgets('logging out works without a connection', (tester) async {
      await pumpApp(tester, api: api);
      await tester.tap(find.text('Profile').last);
      await tester.pumpAndSettle();
      api.offline = true;
      await logOut(tester);
      expect(find.byType(LogInPage), findsOneWidget);
    });

    testWidgets('the next person never sees the previous profile', (
      tester,
    ) async {
      api
        ..on('auth/logout', (_) => (204, null))
        ..on('auth/login', (_) => api.session());
      await pumpApp(tester, api: api);
      await tester.tap(find.text('Profile').last);
      await tester.pumpAndSettle();
      await logOut(tester);

      api
        ..user = {
          'id': 'user-2',
          'displayName': 'Ravi Iyer',
          'email': 'ravi@example.com',
          'emailVerified': true,
          'accountType': 'premium',
          'stats': {
            'entries': 0,
            'entriesToday': 0,
            'streak': 0,
            'milestones': 0,
          },
          'gamification': {'level': 1, 'xp': 0},
        }
        ..on('me', (_) async {
          await Future<void>.delayed(const Duration(seconds: 2));
          return (200, api.user);
        });
      await fillLogIn(tester);
      await tap(tester, 'Log in');
      await tester.tap(find.text('Profile').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Asha Rao'), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text('Ravi Iyer'), findsOneWidget);
    });

    testWidgets('an ended session returns to Log in', (tester) async {
      api
        ..on('me', (_) => FakeApi.failure(401, 'UNAUTHENTICATED'))
        ..on('auth/refresh', (_) => FakeApi.failure(401, 'UNAUTHENTICATED'));
      await pumpApp(tester, api: api);
      expect(find.byType(LogInPage), findsOneWidget);
    });

    testWidgets('Profile offers a retry when it cannot load', (tester) async {
      api.offline = true;
      await pumpApp(tester, api: api);
      await tester.tap(find.text('Profile').last);
      await tester.pumpAndSettle();
      expect(find.text('Could not load your profile'), findsOneWidget);
      api.offline = false;
      await tap(tester, 'Try again');
      expect(find.text('Asha Rao'), findsOneWidget);
    });
  });

  group('layout', () {
    testWidgets('the keyboard does not cover the password field', (
      tester,
    ) async {
      setScreen(tester, const Size(360, 640));
      await pumpApp(tester, api: api, signedIn: false);
      final password = find.byType(TextField).at(2);
      await tester.ensureVisible(password);
      await tester.tap(password);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.getRect(password).bottom, lessThanOrEqualTo(340));
    });

    for (final theme in AppThemeChoice.values) {
      testWidgets('${theme.name}: small phone, large text, accessible', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({'theme': theme.name});
        api.preferences['theme'] = theme.name;
        setScreen(tester, const Size(320, 568));
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final semantics = tester.ensureSemantics();
        Future<void> check() async {
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }

        await openLogIn(tester);
        await check();
        await tap(tester, 'Log in');
        await check();
        await tap(tester, 'Forgot password?');
        await check();
        api.user['emailVerified'] = false;
        await pumpApp(tester, api: api);
        await tester.tap(find.text('Profile').last);
        await tester.pumpAndSettle();
        await check();
        await tester.ensureVisible(find.text('Confirm email'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Confirm email'));
        await tester.pumpAndSettle();
        await check();
        semantics.dispose();
      });

      testWidgets('${theme.name} screens', (tester) async {
        SharedPreferences.setMockInitialValues({'theme': theme.name});
        api.preferences['theme'] = theme.name;
        setScreen(tester, const Size(390, 844));
        Future<void> matches(String name) => expectLater(
          find.byType(BeyondDiaryApp),
          matchesGoldenFile('goldens/${name}_${theme.name}.png'),
        );
        await pumpApp(tester, api: api, signedIn: false);
        await matches('sign_up');
        await tap(tester, 'Sign up');
        await matches('sign_up_errors');
        await tap(tester, 'Log in');
        await matches('log_in');
        api.user['emailVerified'] = false;
        await pumpApp(tester, api: api);
        await tester.tap(find.text('Profile').last);
        await tester.pumpAndSettle();
        await matches('profile');
        await tester.ensureVisible(find.text('Confirm email'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Confirm email'));
        await tester.pumpAndSettle();
        await matches('verify_email');
      }, tags: 'golden');
    }
  });
}
