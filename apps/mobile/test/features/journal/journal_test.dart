import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/entry_card.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/journal/journey_boy.dart';
import 'package:beyond_diary/features/journal/journey_view.dart';
import 'package:beyond_diary/features/progress/living_flame.dart';
import 'package:flutter/gestures.dart';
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

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  Future<void> openJournal(WidgetTester tester) async {
    setScreen(tester, const Size(390, 844));
    await pumpApp(tester, api: api);
    await tap(tester, find.text('Journey').last);
  }

  String daysAgo(int days) {
    final now = DateTime.now();
    return DateTime.utc(
      now.year,
      now.month,
      now.day - days,
    ).toIso8601String().substring(0, 10);
  }

  /// One push with a finger, long enough for the next sign only.
  Future<void> earlier(WidgetTester tester) async {
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -110));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
  }

  /// Everything on the road is always in view, so nothing has to scroll.
  Future<void> touch(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
  }

  Finder signs() => find.byWidgetPredicate(
    (widget) => widget.runtimeType.toString() == '_Sign',
  );

  testWidgets('today comes first and every push shows an earlier day', (
    tester,
  ) async {
    for (var i = 0; i < 5; i++) {
      api.addEntry('$i', date: daysAgo(i * 2), title: 'Day number $i');
    }
    await openJournal(tester);
    expect(signs(), findsNWidgets(3));
    for (var i = 0; i < 5; i++) {
      expect(find.text('Day number $i'), findsOneWidget);
      if (i > 0) expect(find.text('Day number ${i - 1}'), findsNothing);
      await earlier(tester);
    }
    expect(find.text('This is where it all began'), findsOneWidget);
    await touch(tester, find.text('Back to the newest day'));
    expect(find.text('Day number 0'), findsOneWidget);

    await touch(tester, find.text('Read more'));
    expect(find.byTooltip('Delete'), findsOneWidget);
  });

  testWidgets('touching a sign ahead walks there', (tester) async {
    for (var i = 0; i < 4; i++) {
      api.addEntry('$i', date: daysAgo(i), title: 'Day number $i');
    }
    await openJournal(tester);
    // The farthest sign is drawn first.
    await touch(tester, signs().first);
    expect(find.text('Day number 2'), findsOneWidget);
  });

  testWidgets('a wheel comes to rest at a sign', (tester) async {
    for (var i = 0; i < 4; i++) {
      api.addEntry('$i', date: daysAgo(i), title: 'Day number $i');
    }
    await openJournal(tester);
    final wheel = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(find.byType(CustomScrollView)));
    await tester.sendEventToBinding(wheel.scroll(const Offset(0, 53)));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    expect(find.text('Day number 1'), findsOneWidget);
    final scroll = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scroll.position.pixels % 150, 0);
  });

  testWidgets('a day with several entries has one sign and shows each', (
    tester,
  ) async {
    api
      ..addEntry('1', date: daysAgo(0), title: 'In the evening', mood: 'sad')
      ..addEntry('2', date: daysAgo(0), title: 'In the morning')
      ..addEntry('3', date: daysAgo(1), title: 'The day before');
    await openJournal(tester);
    expect(find.text('In the evening'), findsOneWidget);
    expect(find.text('Sad'), findsOneWidget);
    expect(find.text('In the morning'), findsNothing);
    await touch(tester, find.text('1 of 2'));
    expect(find.text('In the morning'), findsOneWidget);
    expect(find.text('2 of 2'), findsOneWidget);
    await earlier(tester);
    expect(find.text('The day before'), findsOneWidget);
  });

  testWidgets('a day without an entry still has its sign today', (
    tester,
  ) async {
    api.addEntry('1', date: daysAgo(3), title: 'Three days ago');
    await openJournal(tester);
    expect(find.textContaining('Nothing written yet today.'), findsOneWidget);
    await earlier(tester);
    expect(find.text('Three days ago'), findsOneWidget);
    expect(find.text('Happy'), findsOneWidget);
  });

  testWidgets('scrolling loads every entry once (API-17)', (tester) async {
    for (var i = 0; i < 45; i++) {
      api.addEntry('$i', date: daysAgo(i), title: 'Entry number $i');
    }
    await openJournal(tester);
    for (var i = 0; i < 12; i++) {
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -400),
        3000,
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
    }
    expect(find.text('This is where it all began'), findsOneWidget);
    expect(
      [
        for (final r in api.sent('entries'))
          if (r.query['date'] == null) r.query['cursor'],
      ],
      [null, '20', '40'],
    );
  });

  testWidgets('a failed next page can be tried again', (tester) async {
    for (var i = 0; i < 25; i++) {
      api.addEntry('$i', date: daysAgo(i), title: 'Entry number $i');
    }
    await openJournal(tester);
    api.offline = true;
    Future<void> toTheEnd() async {
      for (var i = 0; i < 6; i++) {
        await tester.fling(
          find.byType(CustomScrollView),
          const Offset(0, -400),
          3000,
        );
        await tester.pumpAndSettle(const Duration(milliseconds: 50));
      }
    }

    await toTheEnd();
    expect(find.text('Could not load older entries'), findsOneWidget);
    api.offline = false;
    await tap(tester, find.text('Try again'));
    expect(find.text('Entry number 20'), findsOneWidget);
    await toTheEnd();
    expect(find.text('This is where it all began'), findsOneWidget);
  });

  testWidgets('an empty journal invites to write; bookmarks explain', (
    tester,
  ) async {
    await openJournal(tester);
    expect(find.textContaining('Your road starts here.'), findsOneWidget);
    expect(find.text('Soon'), findsNWidgets(2));
    await tap(tester, find.byTooltip('Bookmarks only'));
    expect(find.text('No bookmarks yet'), findsOneWidget);
    await tap(tester, find.byTooltip('Bookmarks only'));
    await tap(tester, find.text('Write an entry'));
    expect(find.text('How was your day?'), findsOneWidget);
  });

  testWidgets('the numbers below the road come from the server', (
    tester,
  ) async {
    api
      ..addEntry('1', date: daysAgo(0))
      ..user['stats'] = {
        'entries': 64,
        'entriesToday': 1,
        'streak': 1,
        'milestones': 1,
      }
      ..on(
        'mood',
        (_) => (
          200,
          {
            'points': <Object?>[],
            'summary': {'sad': 2, 'calm': 5},
          },
        ),
      )
      ..on(
        'milestones',
        (_) => (
          200,
          {
            'items': [
              {'id': 'm', 'title': 'Got placed', 'occurredOn': '2026-05-25'},
            ],
          },
        ),
      );
    await openJournal(tester);
    expect(find.text('64'), findsOneWidget);
    expect(find.text('Mostly Calm'), findsOneWidget);
    expect(api.sent('mood').single.query['period'], 'all_time');
    await touch(tester, find.text('Got placed'));
    expect(find.text('Your milestones'), findsOneWidget);
  });

  testWidgets('a screen reader and very large text get a plain list', (
    tester,
  ) async {
    api
      ..addEntry('1', date: daysAgo(0), title: 'First words')
      ..addEntry('2', date: daysAgo(1), title: 'Second words');
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openJournal(tester);
    expect(find.byType(EntryCard), findsNWidgets(2));
    expect(signs(), findsNothing);
  });

  testWidgets('the road and the fire live, and stop for reduced motion', (
    tester,
  ) async {
    AppMotion.endless = true;
    addTearDown(() => AppMotion.endless = false);
    final stops = JourneyStop.from(
      const [],
      today: DateTime(2026, 5, 25),
      end: JourneyEnd.none,
    );
    Widget road() => JourneyView(
      stops: stops,
      stats: (memories: null, mood: null, milestone: null),
      actions: const [],
      list: const SizedBox(),
      onEntry: (_) {},
      onWrite: () {},
      onMood: () {},
      onMilestones: () {},
      onRetry: () {},
    );
    setScreen(tester, const Size(390, 844));
    for (final child in [
      road(),
      const Scaffold(body: LivingFlame(power: 1, label: 'Fire')),
    ]) {
      await pumpThemed(tester, child, fullPage: true);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await pumpThemed(tester, child, fullPage: true, reduceMotion: true);
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(const SizedBox());
    }
  });

  test('every feeling gives the boy a face of his own', () {
    final faces = {
      for (final feeling in [...Feeling.values, null]) faceNameForTest(feeling),
    };
    expect(faces.length, Feeling.values.length + 1);
  });

  testWidgets('no connection shows an error with a way back', (tester) async {
    setScreen(tester, const Size(390, 844));
    await pumpApp(tester, api: api);
    api
      ..offline = true
      ..addEntry('1');
    await tap(tester, find.text('Journey').last);
    expect(find.text('Could not load your entries'), findsOneWidget);
    api.offline = false;
    await tap(tester, find.text('Try again'));
    await earlier(tester);
    expect(find.text('A quiet day'), findsOneWidget);
  });

  testWidgets('an entry can be read, bookmarked, edited and deleted '
      '(TC-09, TC-30, TC-36)', (tester) async {
    api.addEntry('1', photos: ['http://api.test/photo'], audioUrl: 'http://a');
    await openJournal(tester);
    await earlier(tester);
    await touch(tester, find.text('Read more'));
    expect(find.text('Monday, May 25, 2026'), findsOneWidget);
    expect(find.text('my words for 1'), findsNothing);
    await tap(tester, find.text('Your original words'));
    expect(find.text('my words for 1'), findsOneWidget);
    expect(find.text('Your recording'), findsOneWidget);

    await tap(tester, find.byTooltip('Bookmark'));
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);
    expect(api.entries.single['isBookmarked'], isTrue);

    await tap(tester, find.byTooltip('Edit'));
    await tester.enterText(find.byType(TextFormField), 'A loud day');
    await tap(tester, find.text('Happy'));
    await tap(tester, find.text('Stressed'));
    await tap(tester, find.text('Save changes'));
    expect(find.text('A loud day'), findsOneWidget);
    expect(find.text('Stressed'), findsOneWidget);
    expect(api.sent('entries/1').last.method, 'GET');
    final change = api
        .sent('entries/1')
        .lastWhere((request) => request.method == 'PATCH');
    expect(change.body, {
      'refinedText': 'A loud day',
      'mood': 'stressed',
      'category': 'personal',
    });

    await tap(tester, find.byTooltip('Delete'));
    expect(find.text('Delete this entry?'), findsOneWidget);
    await tap(tester, find.text('Delete').last);
    expect(find.textContaining('Your road starts here.'), findsOneWidget);
    expect(api.entries, isEmpty);
  });

  testWidgets('the calendar shows moods, days and months (TC-11)', (
    tester,
  ) async {
    final today = DateTime.now();
    final date = today.toIso8601String().substring(0, 10);
    final last = DateTime(today.year, today.month, 0);
    api
      ..addEntry('1', date: date, title: 'Written today')
      ..addEntry('2', date: last.toIso8601String().substring(0, 10));
    await openJournal(tester);
    await tap(tester, find.byTooltip('Calendar'));
    expect(find.text('Written today'), findsOneWidget);
    await tap(tester, find.byTooltip('Previous month'));
    expect(find.text('Written today'), findsNothing);
    await tap(tester, find.text('${last.day}'));
    expect(find.text('A quiet day'), findsOneWidget);
    await tap(tester, find.text('1'));
    expect(find.text('No entry on this day'), findsOneWidget);
  });

  testWidgets('milestones open their entry (TC-12)', (tester) async {
    api
      ..addEntry('1', title: 'Got placed today')
      ..on(
        'milestones',
        (_) => (
          200,
          {
            'items': [
              {
                'id': 'm',
                'title': 'Got placed',
                'occurredOn': '2026-05-25',
                'entryId': '1',
              },
            ],
          },
        ),
      );
    setScreen(tester, const Size(390, 844));
    await pumpApp(tester, api: api);
    await tap(tester, find.text('Profile'));
    await tap(tester, find.text('Milestones'));
    expect(find.text('May 25, 2026'), findsOneWidget);
    await tap(tester, find.text('Got placed'));
    expect(find.text('Got placed today'), findsOneWidget);
  });

  testWidgets('streak and achievements match the server', (tester) async {
    Map<String, Object?> badge(String name, int progress, {bool won = false}) =>
        {
          'code': name,
          'name': name,
          'description': 'For $name',
          'progress': progress,
          'goal': 14,
          'unlocked': won,
        };
    api
      ..on(
        'gamification',
        (_) => (
          200,
          {
            'streak': 3,
            'bestStreak': 9,
            'week': [true, true, true, false, false, false, false],
          },
        ),
      )
      ..on(
        'achievements',
        (_) => (
          200,
          {
            'items': [badge('Early', 14, won: true), badge('Champion', 9)],
          },
        ),
      );
    setScreen(tester, const Size(390, 844));
    await pumpApp(tester, api: api);
    await tap(tester, find.text('No streak yet'));
    expect(find.text('3 day streak'), findsOneWidget);
    expect(find.text('Best: 9 days'), findsOneWidget);
    expect(find.byIcon(AppIcons.done), findsNWidgets(3));
    expect(find.text('9 / 14'), findsOneWidget);
    expect(find.text('Early'), findsNothing);
    await tap(tester, find.text('All achievements'));
    expect(find.byType(BadgeRow), findsNWidgets(2));
  });
}
