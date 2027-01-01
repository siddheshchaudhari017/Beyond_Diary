import 'package:beyond_diary/app/app.dart';
import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_api.dart';
import '../support/harness.dart';

/// Every screen of Sprints 9 to 14, opened by its address with real content.
void main() {
  final pages = {
    'home': AppRoutes.home,
    'avatar': AppRoutes.avatar,
    'setup_avatar': AppRoutes.setup,
    'setup_preferences': AppRoutes.setupPreferences,
    'setup_ready': AppRoutes.setupReady,
    'profile': AppRoutes.profile,
    'book': AppRoutes.book,
    'reader': AppRoutes.reader,
    'chapter_edit': AppRoutes.chapterEdit('a'),
    'search': AppRoutes.search,
    'insights': AppRoutes.insights,
    'mood': AppRoutes.mood,
    'mentor': AppRoutes.mentor,
    'premium': AppRoutes.premium,
    'export': AppRoutes.exportData,
    'delete_account': AppRoutes.deleteAccount,
    'time_machine': AppRoutes.timeMachine,
    'letters': AppRoutes.letters,
    'letter': AppRoutes.letter('l1'),
    'letter_new': AppRoutes.letterNew,
    'movie': AppRoutes.movie,
    'podcast': AppRoutes.podcast,
    'share': AppRoutes.shareHighlights,
  };

  FakeApi content(AppThemeChoice theme) {
    final today = DateTime.now();
    final day = DateTime.utc(today.year, today.month);
    const letter = {
      'id': 'l1',
      'deliverOn': '2099-01-01',
      'createdAt': '2026-05-25T10:00:00.000Z',
      'ready': false,
      'body': 'Dear me, stay curious and call your mother.',
    };
    final api = FakeApi()
      ..addChapter(
        'a',
        title: 'The month everything changed',
        content: List.filled(
          40,
          'I walked to the interview and spoke with a calm voice.',
        ).join(' '),
      )
      ..addEntry('e1', title: 'Completed my placement interview today!')
      ..addEntry('e2', title: 'Family dinner night', category: 'family')
      ..insights = {
        'days': 7,
        'entries': 5,
        'recordedDays': 4,
        'productiveDays': 3,
        'newLearnings': 2,
        'achievements': 1,
        'mood': {'label': 'happy', 'score': 0.8},
        'summary': 'You kept going and learned two new things.',
      }
      ..on(
        'mood',
        (_) => (
          200,
          {
            'points': [
              for (final (index, mood) in ['calm', 'happy', 'tired'].indexed)
                {
                  'date': day
                      .add(Duration(days: index * 4))
                      .toIso8601String()
                      .substring(0, 10),
                  'mood': mood,
                },
            ],
          },
        ),
      )
      ..on(
        'future-letters',
        (_) => (
          200,
          {
            'items': [letter],
          },
        ),
      )
      ..on('future-letters/l1', (_) => (200, letter))
      ..on(
        'magical/time-machine',
        (_) => (
          200,
          {
            'items': [
              {
                'year': 2025,
                'entryId': 'e1',
                'entryDate': '2025-05-25',
                'mood': 'calm',
                'snippet': 'A long walk by the river.',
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
                'entryId': 'e1',
                'entryDate': '2026-05-25',
                'title': 'Got placed',
                'text': 'I completed my placement interview today.',
                'mood': 'happy',
                'photoUrl': null,
              },
            ],
          },
        ),
      );
    api.user['avatar'] = Avatar.standardFemale.toJson();
    api.preferences.addAll({'theme': theme.name, 'reminderTime': '20:30'});
    return api;
  }

  Future<void> open(WidgetTester tester, AppThemeChoice theme) async {
    SharedPreferences.setMockInitialValues({'theme': theme.name});
    // The movie would never rest otherwise.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester, api: content(theme));
  }

  Future<void> go(WidgetTester tester, String path) async {
    ProviderScope.containerOf(tester.element(find.byType(BeyondDiaryApp)))
        .read(routerProvider)
        .go(path);
    await tester.pumpAndSettle();
  }

  for (final theme in AppThemeChoice.values) {
    testWidgets('${theme.name}: fits small, large and wide screens', (
      tester,
    ) async {
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final (size, scale) in const [
        (Size(320, 568), 1.0),
        (Size(320, 568), 2.0),
        (Size(1024, 768), 1.0),
      ]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        setScreen(tester, size);
        await open(tester, theme);
        for (final MapEntry(:key, :value) in pages.entries) {
          await go(tester, value);
          expect(tester.takeException(), isNull, reason: '$key $size x$scale');
        }
      }
    });

    testWidgets('${theme.name}: is accessible', (tester) async {
      setScreen(tester, const Size(390, 1200));
      await open(tester, theme);
      final semantics = tester.ensureSemantics();
      final problems = <String>[];
      for (final MapEntry(:key, :value) in pages.entries) {
        await go(tester, value);
        for (final guide in [
          androidTapTargetGuideline,
          labeledTapTargetGuideline,
          // Misreads the thin small text of the tab bar and of text fields;
          // the palette test has their exact values.
          if (!const {'home', 'profile', 'book', 'chapter_edit'}.contains(key))
            textContrastGuideline,
        ]) {
          final result = await guide.evaluate(tester);
          if (!result.passed) problems.add('$key: ${result.reason}');
        }
      }
      semantics.dispose();
      expect(problems, isEmpty, reason: problems.join('\n'));
    });

    testWidgets('${theme.name}: reference images', (tester) async {
      setScreen(tester, const Size(390, 844));
      await open(tester, theme);
      for (final MapEntry(:key, :value) in pages.entries) {
        await go(tester, value);
        // The day and the month change, so these are not compared.
        if (const {'mood', 'time_machine', 'letter_new'}.contains(key)) {
          continue;
        }
        await expectLater(
          find.byType(BeyondDiaryApp),
          matchesGoldenFile('goldens/new_${key}_${theme.name}.png'),
        );
      }
    }, tags: 'golden');
  }
}
