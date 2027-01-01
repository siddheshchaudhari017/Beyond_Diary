import 'package:beyond_diary/app/app.dart';
import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_page.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/avatar/setup_pages.dart';
import 'package:beyond_diary/features/capture/capture_page.dart';
import 'package:beyond_diary/features/home/home_page.dart';
import 'package:beyond_diary/features/premium/premium_page.dart';
import 'package:beyond_diary/features/profile/profile_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_api.dart';
import '../../support/harness.dart';

void main() {
  late FakeApi api;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    api = FakeApi()
      ..user['setupDone'] = false
      ..preferences['reminderTime'] = '20:30';
  });

  Future<void> start(WidgetTester tester) async {
    setScreen(tester, const Size(390, 1500));
    await pumpApp(tester, api: api);
  }

  Future<void> press(WidgetTester tester, Finder finder) async {
    if (finder.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
    }
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder item(String label) => find.bySemanticsLabel(label);

  List<Object?> changes(String path) => [
    for (final request in api.sent(path))
      if (request.method == 'PATCH') request.body,
  ];

  Avatar shown(WidgetTester tester) =>
      tester.widget<AvatarView>(find.byType(AvatarView).first).avatar;

  Future<void> edit(WidgetTester tester) async {
    api.user['setupDone'] = true;
    await start(tester);
    ProviderScope.containerOf(tester.element(find.byType(BeyondDiaryApp)))
        .read(routerProvider)
        .go(AppRoutes.avatar);
    await tester.pumpAndSettle();
  }

  testWidgets('a new account makes an avatar, chooses, and adds an entry', (
    tester,
  ) async {
    await start(tester);
    expect(find.byType(HomePage), findsNothing);
    expect(find.text('Who is the hero of your story?'), findsOneWidget);

    await press(tester, item('Female'));
    expect(shown(tester), Avatar.standardFemale);
    await press(tester, item('Hair style: bob'));
    await press(tester, item('Colour: ginger'));
    await press(tester, find.text('Fashion'));
    await press(tester, item('Tops: dress'));
    await press(tester, item('Colour: red'));
    await press(tester, find.text('Save'));
    final made = Avatar.standardFemale
        .wearing(AvatarPart.hair, 'bob')
        .wearing(AvatarPart.hairColour, 'ginger')
        .wearing(AvatarPart.top, 'dress')
        .wearing(AvatarPart.topColour, 'red');
    expect(changes('me'), [
      {'avatar': made.toJson()},
    ]);

    expect(find.byType(SetupPreferencesPage), findsOneWidget);
    expect(find.text('8:30 PM'), findsOneWidget);
    await press(tester, find.text('Silent'));
    await press(tester, find.textContaining('Marathi'));
    await press(tester, find.text('Send it to my email'));
    expect(changes('me/preferences'), [
      {'reminderSound': 'silent'},
      {'language': 'mr'},
      {'emailReminders': true},
    ]);
    await press(tester, find.text('Continue'));
    expect(changes('me').last, {'setupDone': true});

    expect(find.text('You are all set, Asha!'), findsOneWidget);
    expect(shown(tester), made);
    await press(tester, find.text('Add my first entry'));
    expect(find.byType(CapturePage), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(AvatarView), findsNWidgets(2));
  });

  testWidgets('everything can be skipped; the standard picture is shown', (
    tester,
  ) async {
    await start(tester);
    await press(tester, item('Skip'));
    await press(tester, find.text('Skip'));
    await press(tester, find.text('Later'));
    expect(find.byType(HomePage), findsOneWidget);
    expect(changes('me'), [
      {'setupDone': true},
    ]);
    expect(changes('me/preferences'), isEmpty);
    expect(find.byType(AvatarView), findsNothing);
    expect(
      tester.widget<StreakCard>(find.byType(StreakCard)).character,
      isNull,
    );
    expect(
      tester.widget<AvatarPicture>(find.byType(AvatarPicture)).avatar,
      Avatar.standard,
    );
  });

  testWidgets('people who finished it are not asked again', (tester) async {
    api.user['setupDone'] = true;
    await start(tester);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('the setup stays open when it could not be saved', (
    tester,
  ) async {
    await start(tester);
    await press(tester, item('Skip'));
    api.offline = true;
    await press(tester, find.text('Continue'));
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(SetupPreferencesPage), findsOneWidget);
  });

  testWidgets('a Premium item can be tried on but not saved for free', (
    tester,
  ) async {
    api.user['avatar'] = Avatar.standard.toJson();
    await edit(tester);
    await press(tester, item('Hair style: mohawk, Premium'));
    expect(shown(tester)[AvatarPart.hair], 'mohawk');
    expect(find.text('Trying on'), findsOneWidget);

    await press(tester, find.text('Save'));
    expect(find.textContaining('These need Premium: mohawk'), findsOneWidget);
    expect(changes('me'), isEmpty);
    await press(tester, find.text('Take them off'));
    expect(shown(tester), Avatar.standard);

    await press(tester, item('Hair style: mohawk, Premium'));
    await press(tester, find.text('Save'));
    await press(tester, find.text('See Premium'));
    expect(find.byType(PremiumPage), findsOneWidget);
  });

  testWidgets('with Premium everything can be saved', (tester) async {
    api.user.addAll({
      'accountType': 'premium',
      'avatar': Avatar.standard.toJson(),
    });
    await edit(tester);
    await press(tester, item('Hair style: mohawk, Premium'));
    expect(find.text('Trying on'), findsNothing);
    await press(tester, find.text('Save'));
    expect(changes('me'), hasLength(1));
    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets('steps can be undone, redone and surprised', (tester) async {
    api.user['avatar'] = Avatar.standard.toJson();
    await edit(tester);
    await press(tester, item('Hair style: curly'));
    await press(tester, item('Undo'));
    expect(shown(tester), Avatar.standard);
    await press(tester, item('Redo'));
    expect(shown(tester)[AvatarPart.hair], 'curly');
    final paid = {
      for (final MapEntry(:key, :value)
          in (avatarCatalogue()['parts']! as Map<String, Object?>).entries)
        for (final entry in (value! as List<Map<String, Object?>>))
          if (entry['premium']! as bool) '$key ${entry['code']}',
    };
    for (var i = 0; i < 10; i++) {
      await press(tester, item('Surprise me'));
      for (final MapEntry(:key, :value) in shown(tester).toJson().entries) {
        expect(paid, isNot(contains('$key $value')));
      }
    }
  });

  testWidgets('leaving asks before changes are lost', (tester) async {
    api.user['avatar'] = Avatar.standard.toJson();
    await edit(tester);
    await press(tester, item('Hair style: curly'));
    await press(tester, item('Close'));
    await press(tester, find.text('Cancel'));
    expect(find.byType(AvatarPage), findsOneWidget);
    await press(tester, item('Close'));
    await press(tester, find.text('Leave'));
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(changes('me'), isEmpty);
  });

  testWidgets('trousers are never hidden below a dress', (tester) async {
    api.user['avatar'] = Avatar.standardFemale
        .wearing(AvatarPart.top, 'dress')
        .toJson();
    await edit(tester);
    await press(tester, find.text('Fashion'));
    await press(tester, item('Bottoms'));
    await press(tester, item('Bottoms: skirt'));
    expect(shown(tester)[AvatarPart.top], 'tee');
    expect(find.widgetWithText(AppButton, 'Save'), findsOneWidget);
  });

  testWidgets('reference images', (tester) async {
    setScreen(tester, const Size(390, 844));
    await pumpApp(tester, api: api);
    Future<void> look(String name) => expectLater(
      find.byType(BeyondDiaryApp),
      matchesGoldenFile('goldens/$name.png'),
    );
    await look('choose');
    await press(tester, item('Male'));
    await press(tester, find.text('Fashion'));
    await look('tops');
    await press(tester, item('Hats'));
    await press(tester, item('Hats: crown, Premium'));
    await look('hats');
    setScreen(tester, const Size(1280, 800));
    await tester.pumpAndSettle();
    await press(tester, item('Shoes'));
    await look('wide');
    await press(tester, find.text('Save'));
    await look('premium');
  }, tags: 'golden');
}
