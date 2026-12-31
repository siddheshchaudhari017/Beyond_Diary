import 'package:beyond_diary/app/app.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/features/auth/presentation/log_in_page.dart';
import 'package:beyond_diary/features/auth/presentation/sign_up_page.dart';
import 'package:beyond_diary/features/onboarding/onboarding_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_api.dart';
import '../../support/harness.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('TC-01: shows once, then leads to Sign up', (tester) async {
    await pumpApp(tester, signedIn: false, firstStart: true);
    expect(find.byType(OnboardingPage), findsOneWidget);
    await press(tester, "Let's begin");
    await press(tester, 'Next');
    await press(tester, 'Next');
    expect(find.textContaining('AI providers process'), findsOneWidget);
    await press(tester, 'Create account');
    expect(find.byType(SignUpPage), findsOneWidget);

    await pumpApp(tester, signedIn: false, firstStart: true);
    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(SignUpPage), findsOneWidget);
  });

  testWidgets('leaving before the notice shows it again', (tester) async {
    await pumpApp(tester, signedIn: false, firstStart: true);
    await press(tester, "Let's begin");
    await pumpApp(tester, signedIn: false, firstStart: true);
    expect(find.byType(OnboardingPage), findsOneWidget);
  });

  testWidgets('pages can be swiped, and a member goes to Log in', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: false, firstStart: true);
    for (var i = 0; i < 3; i++) {
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
    }
    await press(tester, 'I already have an account');
    expect(find.byType(LogInPage), findsOneWidget);
  });

  testWidgets('the website shows it at every visit until signed in', (
    tester,
  ) async {
    setScreen(tester, const Size(390, 844));
    for (var visit = 0; visit < 2; visit++) {
      await pumpApp(tester, signedIn: false, website: true);
      expect(find.byType(OnboardingPage), findsOneWidget);
      await press(tester, "Let's begin");
      await press(tester, 'Next');
      await press(tester, 'Next');
      await press(tester, 'Create account');
      expect(find.byType(SignUpPage), findsOneWidget);
      await press(tester, 'Log in');
      expect(find.byType(LogInPage), findsOneWidget);
    }
    await pumpApp(tester, website: true);
    expect(find.byType(OnboardingPage), findsNothing);
  });

  Future<void> logOut(WidgetTester tester) async {
    await press(tester, 'Profile');
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log out'));
    await tester.pumpAndSettle();
    await press(tester, 'Log out');
  }

  testWidgets('logging out on the website shows it, every time', (
    tester,
  ) async {
    setScreen(tester, const Size(390, 1200));
    final api = FakeApi();
    api.on('auth/login', (_) => api.session());
    await pumpApp(tester, api: api, website: true);
    for (var time = 0; time < 2; time++) {
      await logOut(tester);
      expect(find.byType(OnboardingPage), findsOneWidget);
      await press(tester, "Let's begin");
      await press(tester, 'Next');
      await press(tester, 'Next');
      await press(tester, 'I already have an account');
      expect(find.byType(LogInPage), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'a@example.com');
      await tester.enterText(find.byType(TextField).last, 'long password');
      await tester.tap(find.widgetWithText(AppButton, 'Log in'));
      await tester.pumpAndSettle();
      expect(find.byType(LogInPage), findsNothing);
    }
    // A refresh after logging out.
    await logOut(tester);
    await pumpApp(tester, signedIn: null, website: true);
    expect(find.byType(OnboardingPage), findsOneWidget);
  });

  testWidgets('logging out on a phone leads to Log in', (tester) async {
    setScreen(tester, const Size(390, 1200));
    await pumpApp(tester);
    await logOut(tester);
    expect(find.byType(LogInPage), findsOneWidget);
  });

  testWidgets('an address that names Sign up still starts with it', (
    tester,
  ) async {
    tester.platformDispatcher.defaultRouteNameTestValue = '/sign-up';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    await pumpApp(tester, signedIn: false, website: true);
    expect(find.byType(OnboardingPage), findsOneWidget);
  });

  testWidgets('someone signed in never sees it', (tester) async {
    await pumpApp(tester, firstStart: true);
    expect(find.byType(OnboardingPage), findsNothing);
  });

  testWidgets('works with less motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester, signedIn: false, firstStart: true);
    await tester.tap(find.text("Let's begin"));
    await tester.pump();
    await tester.pump();
    expect(find.text('Speak or type'), findsOneWidget);
  });

  testWidgets('small phone, large text, accessible', (tester) async {
    setScreen(tester, const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, signedIn: false, firstStart: true);
    for (final next in ["Let's begin", 'Next', 'Next', null]) {
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      if (next != null) await press(tester, next);
    }
    semantics.dispose();
  });

  for (final theme in [AppThemeChoice.light, AppThemeChoice.cartoon]) {
    testWidgets('${theme.name} pages', (tester) async {
      SharedPreferences.setMockInitialValues({'theme': theme.name});
      setScreen(tester, const Size(390, 844));
      await pumpApp(tester, signedIn: false, firstStart: true);
      final semantics = tester.ensureSemantics();
      for (final (i, next) in ["Let's begin", 'Next', 'Next', null].indexed) {
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(
          find.byType(BeyondDiaryApp),
          matchesGoldenFile('goldens/onboarding_${i + 1}_${theme.name}.png'),
        );
        if (next != null) await press(tester, next);
      }
      semantics.dispose();
    }, tags: 'golden');
  }
}
