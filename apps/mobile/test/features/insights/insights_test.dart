import 'dart:async';

import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/features/insights/insights_views.dart';
import 'package:beyond_diary/features/insights/living_robot.dart';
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
    api.insights = {
      'days': 30,
      'entries': 9,
      'recordedDays': 6,
      'productiveDays': 3,
      'newLearnings': 1,
      'achievements': 2,
      'mood': {'label': 'grateful', 'score': 0.75},
      'summary': null,
    };
  });

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String title) async {
    setScreen(tester, const Size(390, 1000));
    await pumpApp(tester, api: api);
    await tap(tester, find.text(title));
  }

  testWidgets('shows the counted numbers, without inventing an AI text', (
    tester,
  ) async {
    await open(tester, 'Insights');
    expect(find.text('6 days'), findsOneWidget);
    expect(find.text('3 days'), findsOneWidget);
    expect(find.text('Mostly Grateful'), findsOneWidget);
    expect(find.text('1 thing'), findsOneWidget);
    expect(
      [
        for (final ring in tester.widgetList<AppProgressRing>(
          find.byType(AppProgressRing),
        ))
          ring.percent,
      ],
      [20, 75, 10],
    );
    expect(find.text('At a glance'), findsOneWidget);
    expect(find.text('You wrote 9 entries on 6 days.'), findsOneWidget);
    expect(find.text('AI insight'), findsNothing);
  });

  testWidgets('another period loads its own numbers and AI text', (
    tester,
  ) async {
    await open(tester, 'Insights');
    api.insights = {...api.insights, 'summary': 'A year of learning.'};
    await tap(tester, find.text('This month'));
    await tap(tester, find.text('This year'));
    expect(api.sent('insights').map((r) => r.query['period']), [
      'this_month',
      'this_year',
    ]);
    expect(find.text('AI insight'), findsOneWidget);
    expect(find.text('A year of learning.'), findsOneWidget);
  });

  testWidgets('an empty period invites to write', (tester) async {
    api.insights = {...api.insights, 'entries': 0, 'mood': null};
    await open(tester, 'Insights');
    expect(find.text('Nothing to show yet'), findsOneWidget);
    expect(find.byType(AppProgressRing), findsNothing);
  });

  group('mood', () {
    void moods(List<String> now, List<String> before) {
      final today = DateTime.now();
      api.on('mood', (request) {
        final past = request.query['period'] == 'last_month';
        final first = DateTime.utc(
          today.year,
          past ? today.month - 1 : today.month,
        );
        return (
          200,
          {
            'points': [
              for (final (index, mood) in (past ? before : now).indexed)
                {
                  'date': first
                      .add(Duration(days: index))
                      .toIso8601String()
                      .substring(0, 10),
                  'mood': mood,
                },
            ],
            'summary': <String, Object?>{},
          },
        );
      });
    }

    testWidgets('compares with last month', (tester) async {
      moods(['happy', 'calm'], ['sad', 'angry', 'tired']);
      await open(tester, 'Mood tracker');
      expect(find.byType(MoodChart), findsOneWidget);
      expect(find.text('Your mood is better than last month.'), findsOneWidget);
      moods(['sad'], ['happy']);
      await open(tester, 'Mood tracker');
      expect(find.textContaining('feels harder'), findsOneWidget);
    });

    testWidgets('compares nothing without last month', (tester) async {
      moods(['happy'], []);
      await open(tester, 'Mood tracker');
      expect(find.textContaining('last month.'), findsNothing);
      await tap(tester, find.text('This month'));
      await tap(tester, find.text('Last month'));
      expect(find.text('No moods in this month'), findsOneWidget);
    });
  });

  group('mentor', () {
    FakeReply reply(String kind, String? text, [List<String> ids = const []]) =>
        (200, {'kind': kind, 'reply': text, 'sourceEntryIds': ids});

    testWidgets('notices real numbers and answers from the diary', (
      tester,
    ) async {
      api
        ..addEntry('e1', title: 'The walk')
        ..insights = {...api.insights, 'days': 7, 'recordedDays': 4}
        ..on('mentor/messages', (_) => reply('answer', 'Walk more.', ['e1']));
      await open(tester, 'AI mentor');
      expect(find.text("Hey Asha! Here's what I noticed this week."), findsOne);
      expect(find.text('You wrote on 4 of 7 days.'), findsOneWidget);
      expect(find.text('You learned something new once.'), findsOneWidget);
      await tap(tester, find.text("Let's improve together"));
      expect(find.text('Walk more.'), findsOneWidget);
      expect(find.text("Let's improve together"), findsNothing);
      await tap(tester, find.text('Entry 1'));
      expect(find.text('The walk'), findsWidgets);
    });

    testWidgets('shows support, and says when it knows too little', (
      tester,
    ) async {
      api.on(
        'mentor/messages',
        (_) => reply('support', 'Please call someone.'),
      );
      await open(tester, 'AI mentor');
      Future<void> ask(String words) async {
        await tester.enterText(find.byType(TextField), words);
        await tap(tester, find.text('Send'));
      }

      await ask('I feel lost');
      expect(find.text('Please call someone.'), findsOneWidget);
      api.on('mentor/messages', (_) => reply('not_enough_history', null));
      await ask('And now?');
      expect(find.textContaining('I know too little'), findsOneWidget);
    });

    testWidgets('keeps the question when the AI is not available', (
      tester,
    ) async {
      api.on('mentor/messages', (_) => FakeApi.failure(503, 'AI_UNAVAILABLE'));
      await open(tester, 'AI mentor');
      await tester.enterText(find.byType(TextField), 'How am I?');
      await tap(tester, find.text('Send'));
      expect(find.textContaining('not available right now'), findsOneWidget);
      expect(find.text('How am I?'), findsOneWidget);
    });

    testWidgets('the robot reads along, thinks, talks and cares', (
      tester,
    ) async {
      final answer = Completer<FakeReply>();
      api.on('mentor/messages', (_) => answer.future);
      RobotMood mood() =>
          tester.widget<LivingRobot>(find.byType(LivingRobot)).mood;
      await open(tester, 'AI mentor');
      expect(mood(), RobotMood.calm);
      await tester.enterText(find.byType(TextField), 'How am I?');
      await tester.pump();
      expect(mood(), RobotMood.reading);
      await tester.tap(find.text('Send'));
      await tester.pump();
      expect(mood(), RobotMood.thinking);
      answer.complete(reply('answer', 'You do well.'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(mood(), RobotMood.talking);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(mood(), RobotMood.calm);

      api.on('mentor/messages', (_) => reply('support', 'Call someone.'));
      await tester.enterText(find.byType(TextField), 'I feel lost');
      await tester.tap(find.text('Send'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(mood(), RobotMood.caring);
      await tester.pump(const Duration(seconds: 10));
    });
  });
}
