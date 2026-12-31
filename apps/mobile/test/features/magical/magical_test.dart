import 'package:beyond_diary/app/app.dart';
import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/features/magical/recap_pages.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_api.dart';
import '../../support/fake_device.dart';
import '../../support/harness.dart';

void main() {
  late FakeApi api;
  late FakeDevice device;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    api = FakeApi();
    device = FakeDevice();
  });

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String title) async {
    setScreen(tester, const Size(390, 1000));
    await pumpApp(tester, api: api, device: device);
    await tester.ensureVisible(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title));
    // Not pumpAndSettle: the movie never rests.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
  }

  void moments() => api.on(
    'magical/recap',
    (_) => (
      200,
      {
        'scenes': [
          for (final (index, title) in ['Got placed', null].indexed)
            {
              'entryId': 'e$index',
              'entryDate': '2026-05-2$index',
              'title': title,
              'text': 'Moment $index',
              'mood': 'happy',
              'photoUrl': null,
            },
        ],
      },
    ),
  );

  testWidgets('time machine asks for today and groups by year', (tester) async {
    api.on(
      'magical/time-machine',
      (_) => (
        200,
        {
          'items': [
            for (final year in [2025, 2024])
              {
                'year': year,
                'entryId': '$year',
                'entryDate': '$year-05-25',
                'mood': 'calm',
                'snippet': 'Back in $year',
              },
          ],
        },
      ),
    );
    await open(tester, 'Time machine');
    final today = DateTime.now();
    String two(int n) => '$n'.padLeft(2, '0');
    expect(
      api.sent('magical/time-machine').single.query['monthDay'],
      '${two(today.month)}-${two(today.day)}',
    );
    expect(find.text('2025'), findsOneWidget);
    expect(find.text('Back in 2024'), findsOneWidget);
  });

  group('letters', () {
    Map<String, Object?> letter(String id, {required bool ready}) => {
      'id': id,
      'deliverOn': '2099-01-01',
      'createdAt': '2026-05-25T10:00:00.000Z',
      'ready': ready,
    };

    testWidgets('a sealed letter asks before it opens', (tester) async {
      api
        ..on(
          'future-letters',
          (_) => (
            200,
            {
              'items': [letter('l1', ready: false)],
            },
          ),
        )
        ..on(
          'future-letters/l1',
          (_) => (200, {...letter('l1', ready: false), 'body': 'Dear me'}),
        );
      await open(tester, 'Future letters');
      await tap(tester, find.text('Opens on January 1, 2099'));
      expect(find.text('Open it early?'), findsOneWidget);
      expect(api.sent('future-letters/l1'), isEmpty);
      await tap(tester, find.text('Open now'));
      expect(find.text('Dear me'), findsOneWidget);
    });

    testWidgets('writing needs words and seals for one year', (tester) async {
      await open(tester, 'Future letters');
      await tap(tester, find.text('Write a letter'));
      await tap(tester, find.text('Seal the letter'));
      expect(find.text('Write a few words first'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Stay kind.');
      api.on(
        'future-letters',
        (request) => request.method == 'POST'
            ? (201, {...letter('l2', ready: false), 'body': 'Stay kind.'})
            : (
                200,
                {
                  'items': [letter('l2', ready: false)],
                },
              ),
      );
      await tap(tester, find.text('Seal the letter'));
      final today = DateTime.now();
      final sent =
          api.requests
                  .lastWhere(
                    (r) => r.path == 'future-letters' && r.method == 'POST',
                  )
                  .body!
              as Map<String, Object?>;
      expect(sent['body'], 'Stay kind.');
      expect(sent['deliverOn'], startsWith('${today.year + 1}-'));
      expect(find.text('Opens on January 1, 2099'), findsOneWidget);
    });
  });

  testWidgets('a page opened by its address still has a way out', (
    tester,
  ) async {
    setScreen(tester, const Size(390, 1000));
    await pumpApp(tester, api: api);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(BeyondDiaryApp)),
    ).read(routerProvider)..go(AppRoutes.letterNew);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Hello.');
    api.on(
      'future-letters',
      (request) => request.method == 'POST'
          ? (201, <String, Object?>{})
          : (200, {'items': <Object?>[]}),
    );
    await tap(tester, find.text('Seal the letter'));
    expect(tester.takeException(), isNull);
    expect(find.text('Write to your future self'), findsOneWidget);
    await tap(tester, find.byTooltip('Go to the start'));
    expect(router.state.matchedLocation, AppRoutes.home);
  });

  testWidgets('only the chosen highlights are shared', (tester) async {
    for (var i = 0; i < 12; i++) {
      api.addEntry('e$i', title: 'Entry $i');
    }
    api.on(
      'share/highlights',
      (_) => (
        200,
        {
          'items': [
            {'entryId': 'e1', 'entryDate': '2026-05-25', 'text': 'First line.'},
          ],
        },
      ),
    );
    await open(tester, 'Share highlights');
    await tap(tester, find.text('Entry 1'));
    await tap(tester, find.text('Entry 2'));
    await tap(tester, find.text('Entry 2'));
    await tap(tester, find.text('Share 1 moment'));
    expect(api.sent('share/highlights').single.body, {
      'entryIds': ['e1'],
    });
    expect(device.shared, ['May 25, 2026\nFirst line.']);
    for (final i in [0, 2, 3, 4, 5, 6, 7, 8, 9, 10]) {
      await tap(tester, find.text('Entry $i'));
    }
    expect(find.text('Share 10 moments'), findsOneWidget);
    expect(find.text('You can share 10 at once'), findsOneWidget);
  });

  testWidgets('the movie plays by itself, pauses and ends', (tester) async {
    moments();
    await open(tester, 'Life movie');
    expect(find.text('Got placed'), findsOneWidget);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump(const Duration(seconds: 20));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Moment 0'), findsOneWidget);
    await tester.tap(find.byTooltip('Play'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Moment 1'), findsOneWidget);
    await tester.tap(find.byTooltip('Next scene'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('To be continued'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('with reduced motion the movie waits for a tap', (tester) async {
    await pumpThemed(
      tester,
      MovieView([
        for (final text in ['One', 'Two'])
          (
            entryId: text,
            date: DateTime(2026, 5),
            title: null,
            text: text,
            feeling: null,
            photoUrl: null,
          ),
      ]),
      reduceMotion: true,
      fullPage: true,
    );
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('One'), findsOneWidget);
    await tester.tap(find.text('One'));
    await tester.pump();
    expect(find.text('Two'), findsOneWidget);
  });

  testWidgets('the podcast reads one moment after another', (tester) async {
    moments();
    await open(tester, 'My podcast');
    await tap(tester, find.text('Play'));
    expect(device.speaker.said, ['May 20, 2026. Got placed. Moment 0']);
    device.speaker.finish();
    await tester.pumpAndSettle();
    expect(device.speaker.said.last, 'May 21, 2026. Moment 1');
    await tap(tester, find.text('Pause'));
    expect(find.textContaining('no voice'), findsNothing);
    await tap(tester, find.text('Play'));
    expect(device.speaker.said, hasLength(3), reason: 'goes on where it was');
    device.speaker.finish();
    await tester.pumpAndSettle();
    expect(find.text('Play'), findsOneWidget);

    device.speaker.works = false;
    await tap(tester, find.byType(AppCard).first);
    expect(find.textContaining('no voice'), findsOneWidget);
  });

  testWidgets('without moments both explain what to do', (tester) async {
    await open(tester, 'Life movie');
    expect(find.text('Your story is just starting'), findsOneWidget);
    await open(tester, 'My podcast');
    expect(find.text('Your story is just starting'), findsOneWidget);
  });
}
