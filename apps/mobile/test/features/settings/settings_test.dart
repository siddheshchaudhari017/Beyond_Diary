import 'package:beyond_diary/app/app.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/features/profile/edit_profile_page.dart';
import 'package:beyond_diary/features/profile/profile_page.dart';
import 'package:beyond_diary/features/settings/info_pages.dart';
import 'package:beyond_diary/features/settings/settings_page.dart';
import 'package:beyond_diary/features/shell/app_shell.dart';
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

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openProfile(WidgetTester tester) async {
    await pumpApp(tester, api: api);
    await press(tester, find.text('Profile').last);
  }

  Future<void> openSettings(WidgetTester tester) async {
    await openProfile(tester);
    await press(tester, find.byTooltip('Settings'));
    expect(find.byType(SettingsPage), findsOneWidget);
  }

  List<Object?> saved() => [
    for (final request in api.sent('me/preferences'))
      if (request.body != null) request.body,
  ];

  testWidgets('TC-25: the theme is saved and survives a restart', (
    tester,
  ) async {
    AppColors shown() => tester.element(find.byType(AppShell)).colors;
    await openSettings(tester);
    for (final (name, colors) in [
      ('Light', AppColors.light),
      ('Dark', AppColors.dark),
    ]) {
      await press(tester, find.text('Theme'));
      await press(tester, find.text(name));
      expect(tester.element(find.byType(SettingsPage)).colors, colors);
    }
    expect(saved(), [
      {'theme': 'light'},
      {'theme': 'dark'},
    ]);

    // Without a connection, so the phone's own copy decides.
    api.offline = true;
    await pumpApp(tester, api: api);
    expect(shown(), AppColors.dark);
  });

  testWidgets('a new phone gets the theme saved on the server', (tester) async {
    api.preferences['theme'] = 'dark';
    await pumpApp(tester, api: api);
    expect(tester.element(find.byType(AppShell)).colors, AppColors.dark);
  });

  testWidgets('TC-24: only finished languages are offered', (tester) async {
    await openSettings(tester);
    await press(tester, find.text('Language'));
    expect(find.text('English'), findsNWidgets(2));
    await press(tester, find.text('English').last);
    expect(saved(), isEmpty);
  });

  testWidgets('the reminder sound is saved', (tester) async {
    await openSettings(tester);
    await press(tester, find.text('Reminder sound'));
    await press(tester, find.text('Phone default'));
    expect(saved(), [
      {'reminderSound': 'default'},
    ]);
    expect(find.text('Phone default'), findsOneWidget);
  });

  testWidgets('the bell opens the reminder; each choice is saved', (
    tester,
  ) async {
    await pumpApp(tester, api: api);
    await press(tester, find.byTooltip('Daily reminder'));
    expect(find.textContaining('not connected yet'), findsOneWidget);
    expect(find.text('Email'), findsNothing);

    await press(tester, find.text('Remind me every day'));
    expect(find.text('7:30 PM'), findsOneWidget);
    await press(tester, find.text('Email'));
    await press(tester, find.text('Phone notification'));
    await press(tester, find.text('Time'));
    await press(tester, find.text('AM'));
    await press(tester, find.text('OK'));
    expect(find.text('7:30 AM'), findsOneWidget);
    await press(tester, find.text('Remind me every day'));
    expect(find.text('Time'), findsNothing);
    expect(saved(), [
      {'reminderTime': '19:30'},
      {'emailReminders': true},
      {'pushReminders': false},
      {'reminderTime': '07:30'},
      {'reminderTime': null},
    ]);
  });

  testWidgets('a choice that was not saved is not shown as saved', (
    tester,
  ) async {
    await openSettings(tester);
    api.offline = true;
    await press(tester, find.text('Theme'));
    await press(tester, find.text('Dark'));
    expect(find.byType(SnackBar), findsOneWidget);
    expect(tester.element(find.byType(SettingsPage)).colors, AppColors.cartoon);
  });

  testWidgets('Settings that cannot load offer a retry; Log out stays', (
    tester,
  ) async {
    api.on('me/preferences', (_) => FakeApi.failure(500, 'INTERNAL'));
    await openSettings(tester);
    expect(find.text('Could not load your settings'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
    api.on('me/preferences', (_) => (200, api.preferences));
    await press(tester, find.text('Try again'));
    expect(find.text('Reminder sound'), findsOneWidget);
  });

  testWidgets('every information row opens its page', (tester) async {
    await openSettings(tester);
    for (final (row, page) in [
      ('Privacy & security', PrivacyPage),
      ('Help & support', HelpPage),
      ('About us', AboutPage),
    ]) {
      await press(tester, find.text(row));
      expect(find.byType(page), findsOneWidget);
      if (page == AboutPage) {
        await press(tester, find.text('Open source licences'));
        expect(find.byType(LicensePage), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPage), findsOneWidget);
    }
  });

  testWidgets('name and tagline remain after a restart', (tester) async {
    await openProfile(tester);
    await press(tester, find.text('Edit profile'));
    await tester.enterText(find.byType(TextField).at(0), ' ');
    await press(tester, find.text('Save changes'));
    expect(find.byType(EditProfilePage), findsOneWidget);
    expect(api.sent('me').where((r) => r.body != null), isEmpty);

    await tester.enterText(find.byType(TextField).at(0), ' Asha R ');
    await tester.enterText(find.byType(TextField).at(1), 'Dream. Plan. Do.');
    await press(tester, find.text('Save changes'));
    expect(find.byType(EditProfilePage), findsNothing);
    expect(find.text('Asha R'), findsOneWidget);
    expect(find.text('Dream. Plan. Do.'), findsOneWidget);

    await openProfile(tester);
    expect(find.text('Dream. Plan. Do.'), findsOneWidget);

    await press(tester, find.text('Edit profile'));
    await tester.enterText(find.byType(TextField).at(1), '');
    await press(tester, find.text('Save changes'));
    expect(find.text('Dream. Plan. Do.'), findsNothing);
  });

  testWidgets('a failed profile save keeps what was typed', (tester) async {
    await openProfile(tester);
    await press(tester, find.text('Edit profile'));
    api.offline = true;
    await tester.enterText(find.byType(TextField).at(1), 'Still here');
    await press(tester, find.text('Save changes'));
    expect(find.byType(EditProfilePage), findsOneWidget);
    expect(find.text('Still here'), findsOneWidget);
  });

  const routes = {'settings': 'Settings', 'edit_profile': 'Edit profile'};

  for (final theme in AppThemeChoice.values) {
    void useTheme() {
      SharedPreferences.setMockInitialValues({'theme': theme.name});
      api.preferences.addAll({'theme': theme.name, 'reminderTime': '19:30'});
      api.user['tagline'] = 'Dream. Plan. Achieve.';
    }

    testWidgets('${theme.name}: small phone, large text, accessible', (
      tester,
    ) async {
      useTheme();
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

      await openSettings(tester);
      await check();
      for (final row in [
        'Daily reminder',
        'Reminder sound',
        'Privacy & security',
        'Help & support',
        'About us',
      ]) {
        await press(tester, find.text(row));
        await check();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await openProfile(tester);
      await check();
      await press(tester, find.text('Edit profile'));
      await check();
      semantics.dispose();
    });

    testWidgets('${theme.name} screens', (tester) async {
      useTheme();
      setScreen(tester, const Size(390, 844));
      Future<void> matches(String name) => expectLater(
        find.byType(BeyondDiaryApp),
        matchesGoldenFile('goldens/${name}_${theme.name}.png'),
      );
      await openProfile(tester);
      expect(find.byType(ProfilePage), findsOneWidget);
      for (final MapEntry(key: name, value: label) in routes.entries) {
        await press(
          tester,
          name == 'settings' ? find.byTooltip(label) : find.text(label),
        );
        await matches(name);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await press(tester, find.byTooltip('Settings'));
      await press(tester, find.text('Daily reminder'));
      await matches('reminder');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await press(tester, find.text('Theme'));
      await matches('theme_picker');
    }, tags: 'golden');
  }
}
