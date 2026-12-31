import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/entry_card.dart';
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
    await tap(tester, find.text('Journal').last);
  }

  testWidgets('scrolling loads every entry once (API-17)', (tester) async {
    for (var i = 0; i < 45; i++) {
      api.addEntry('$i', title: 'Entry number $i');
    }
    await openJournal(tester);
    final last = find.text('Entry number 44');
    await tester.scrollUntilVisible(
      last,
      400,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(last, findsOneWidget);
    expect(
      [for (final r in api.sent('entries')) r.query['cursor']],
      [null, '20', '40'],
    );
  });

  testWidgets('a failed next page can be tried again', (tester) async {
    for (var i = 0; i < 25; i++) {
      api.addEntry('$i', title: 'Entry number $i');
    }
    await openJournal(tester);
    api.offline = true;
    await tester.fling(
      find.byType(EntryCard).first,
      const Offset(0, -4000),
      6000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not load older entries'), findsOneWidget);
    api.offline = false;
    await tap(tester, find.text('Try again'));
    await tester.fling(
      find.byType(EntryCard).last,
      const Offset(0, -4000),
      6000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Entry number 24'), findsOneWidget);
  });

  testWidgets('an empty journal invites to write; bookmarks explain', (
    tester,
  ) async {
    await openJournal(tester);
    expect(find.text('Your journey starts here'), findsOneWidget);
    await tap(tester, find.byTooltip('Bookmarks only'));
    expect(find.text('No bookmarks yet'), findsOneWidget);
    await tap(tester, find.byTooltip('Bookmarks only'));
    await tap(tester, find.text('Write an entry'));
    expect(find.text('How was your day?'), findsOneWidget);
  });

  testWidgets('no connection shows an error with a way back', (tester) async {
    setScreen(tester, const Size(390, 844));
    await pumpApp(tester, api: api);
    api
      ..offline = true
      ..addEntry('1');
    await tap(tester, find.text('Journal').last);
    expect(find.text('Could not load your entries'), findsOneWidget);
    api.offline = false;
    await tap(tester, find.text('Try again'));
    expect(find.text('A quiet day'), findsOneWidget);
  });

  testWidgets('an entry can be read, bookmarked, edited and deleted '
      '(TC-09, TC-30, TC-36)', (tester) async {
    api.addEntry('1', photos: ['http://api.test/photo'], audioUrl: 'http://a');
    await openJournal(tester);
    await tap(tester, find.text('A quiet day'));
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
    expect(find.text('Your journey starts here'), findsOneWidget);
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
