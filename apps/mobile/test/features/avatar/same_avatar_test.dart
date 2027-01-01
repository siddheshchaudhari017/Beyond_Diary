import 'package:beyond_diary/app/app.dart';
import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/device/speaker.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/home/motivation.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/journal/journey_road.dart';
import 'package:beyond_diary/features/premium/story_book.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_api.dart';
import '../../support/fake_device.dart';
import '../../support/harness.dart';

/// The pictures of a boy that used to stand for everyone.
const _someoneElse = {
  AppArt.boyCelebrating,
  AppArt.boyThinking,
  AppArt.boyWriting,
  AppArt.boyPortrait,
  AppArt.bookCover,
  AppArt.bookCoverDark,
};

void main() {
  late FakeApi api;
  late FakeDevice device;
  final mine = Avatar.standardFemale
      .wearing(AvatarPart.hair, 'bun')
      .wearing(AvatarPart.glasses, 'round')
      .wearing(AvatarPart.topColour, 'teal');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    device = FakeDevice();
    api = FakeApi()
      ..addEntry('1')
      ..addChapter('a')
      ..user['avatar'] = mine.toJson()
      ..on(
        'mood',
        (_) => (
          200,
          {
            'points': [
              {
                'date': DateTime.now().toIso8601String().substring(0, 10),
                'mood': 'sad',
              },
            ],
          },
        ),
      )
      ..on(
        'magical/recap',
        (_) => (
          200,
          {
            'scenes': [
              {
                'entryId': '1',
                'entryDate': '2026-05-20',
                'title': null,
                'text': 'I sang.',
                'mood': 'happy',
                'photoUrl': null,
              },
            ],
          },
        ),
      );
  });

  Future<void> open(WidgetTester tester, String path) async {
    ProviderScope.containerOf(tester.element(find.byType(BeyondDiaryApp)))
        .read(routerProvider)
        .go(path);
    // Not pumpAndSettle: the movie never rests.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Set<Avatar> seen(WidgetTester tester) => {
    for (final view in tester.widgetList<AvatarView>(find.byType(AvatarView)))
      view.avatar,
    for (final picture in tester.widgetList<AvatarPicture>(
      find.byType(AvatarPicture),
    ))
      picture.avatar,
    for (final cover in tester.widgetList<BookCover>(find.byType(BookCover)))
      cover.avatar,
    for (final paint in tester.widgetList<CustomPaint>(
      find.byType(CustomPaint),
    ))
      if (paint.painter case final JourneyPainter road) road.avatar,
  };

  testWidgets('every page shows the character that the user made', (
    tester,
  ) async {
    setScreen(tester, const Size(390, 1600));
    await pumpApp(tester, api: api, device: device);
    for (final path in [
      AppRoutes.home,
      AppRoutes.journal,
      AppRoutes.book,
      AppRoutes.reader,
      AppRoutes.premium,
      AppRoutes.profile,
      AppRoutes.mood,
      AppRoutes.timeMachine,
      AppRoutes.letters,
      AppRoutes.letterNew,
      AppRoutes.movie,
      AppRoutes.podcast,
      AppRoutes.entry('1'),
    ]) {
      await open(tester, path);
      expect(seen(tester), {mine}, reason: path);
      for (final art in tester.widgetList<AppArtwork>(
        find.byType(AppArtwork),
      )) {
        expect(_someoneElse, isNot(contains(art.art)), reason: path);
      }
    }
  });

  testWidgets('the tab of the profile is the head of the user', (tester) async {
    setScreen(tester, const Size(390, 844));
    await pumpApp(tester, api: api);
    final head = find.byWidgetPredicate(
      (widget) => widget is AvatarPicture && widget.part == AvatarPicture.head,
    );
    expect(tester.widget<AvatarPicture>(head).avatar, mine);
    await tester.tap(head);
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsWidgets);
  });

  for (final (body, voice) in [
    ('female', SpeakerVoice.female),
    ('male', SpeakerVoice.male),
  ]) {
    testWidgets('a $body character tells the podcast with a $body voice', (
      tester,
    ) async {
      api.user['avatar'] = mine.wearing(AvatarPart.body, body).toJson();
      setScreen(tester, const Size(390, 1000));
      await pumpApp(tester, api: api, device: device);
      await open(tester, AppRoutes.podcast);
      AvatarView speaker() => tester.widget(find.byType(AvatarView).last);
      expect(speaker().talking, isFalse);
      await tester.tap(find.text('Play'));
      await tester.pump();
      expect(device.speaker.voices, [voice]);
      expect(speaker().talking, isTrue);
      expect(speaker().action, AvatarAction.speak);
      device.speaker.finish();
      await tester.pumpAndSettle();
      expect(speaker().talking, isFalse);
    });
  }

  group('the character on Home', () {
    AvatarView character(WidgetTester tester) =>
        tester.widget(find.byType(AvatarView));

    testWidgets('does and says what the AI decided', (tester) async {
      api.motivation = {
        ...api.motivation,
        'source': 'ai',
        'reason': 'improving',
        'gesture': 'clap',
        'feeling': 'excited',
        'message': 'You sang again after a long time. Lovely!',
      };
      setScreen(tester, const Size(390, 844));
      await pumpApp(tester, api: api);
      expect(character(tester).action, AvatarAction.clap);
      expect(character(tester).feeling, Feeling.excited);
      expect(
        find.text('You sang again after a long time. Lovely!'),
        findsOneWidget,
      );
      expect(find.text('It shows!'), findsOneWidget);
    });

    testWidgets('changes when the answer of the AI arrives', (tester) async {
      api.motivation = {...api.motivation, 'updating': true};
      setScreen(tester, const Size(390, 844));
      await pumpApp(tester, api: api);
      expect(character(tester).action, AvatarAction.motivate);
      expect(find.text("Ready to write today's chapter?"), findsOneWidget);
      api.motivation = {
        ...api.motivation,
        'gesture': 'proud',
        'message': 'Your week was full of music.',
        'updating': false,
      };
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(character(tester).action, AvatarAction.proud);
      expect(find.text('Your week was full of music.'), findsOneWidget);
    });

    testWidgets('waves without a server and jumps when tapped', (tester) async {
      api.on('insights/motivation', (_) => FakeApi.failure(500, 'INTERNAL'));
      setScreen(tester, const Size(390, 844));
      await pumpApp(tester, api: api);
      expect(character(tester).action, AvatarAction.wave);
      await tester.tap(find.byType(AvatarView));
      await tester.pump();
      expect(character(tester).reaction, 1);
      await tester.pumpAndSettle();
    });
  });

  test('the app knows every gesture and has words for every reason', () {
    final source = serverFile('insights/motivation.ts');
    List<String> codes(String start, String end) {
      final from = source.indexOf(start);
      return [
        for (final match in RegExp(
          "'([a-z_]+)'",
        ).allMatches(source.substring(from, source.indexOf(end, from))))
          match[1]!,
      ];
    }

    final gestures = codes('export const GESTURES', ']');
    expect(gestures, hasLength(7));
    for (final gesture in gestures) {
      expect(AvatarAction.values.asNameMap(), contains(gesture));
    }
    expect(codes('export type Reason', ';').toSet(), {
      for (final reason in MotivationReason.values) reason.code,
    });
  });
}
