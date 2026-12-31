import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/features/gallery/gallery_page.dart';
import 'package:beyond_diary/features/gallery/gallery_screens.dart';
import 'package:beyond_diary/features/insights/insights_views.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/harness.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    SampleScreen screen, {
    AppThemeChoice theme = AppThemeChoice.light,
    double textScale = 1,
  }) async {
    await pumpThemed(
      tester,
      SampleScreenPage(screen),
      theme: theme,
      textScale: textScale,
      // The microphone never rests otherwise.
      reduceMotion: true,
      fullPage: true,
    );
    await loadArt(tester);
    await tester.pumpAndSettle();
  }

  for (final screen in SampleScreen.values) {
    for (final theme in AppThemeChoice.values) {
      final name = '${theme.name} ${screen.name}';
      testWidgets('$name fits and is accessible', (tester) async {
        for (final (size, scale) in const [
          (Size(320, 568), 1.0),
          (Size(320, 568), 2.0),
          (Size(1024, 768), 1.0),
        ]) {
          setScreen(tester, size);
          await open(tester, screen, theme: theme, textScale: scale);
          expect(tester.takeException(), isNull, reason: '$size x$scale');
        }
        setScreen(tester, const Size(390, 1200));
        final semantics = tester.ensureSemantics();
        await open(tester, screen, theme: theme);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });

      testWidgets('$name reference image', (tester) async {
        setScreen(tester, const Size(390, 844));
        await open(tester, screen, theme: theme);
        await expectLater(
          find.byType(SampleScreenPage),
          matchesGoldenFile('goldens/screen_${screen.name}_${theme.name}.png'),
        );
      }, tags: 'golden');
    }
  }

  testWidgets('the gallery opens every screen, marked as a sample', (
    tester,
  ) async {
    setScreen(tester, const Size(390, 1500));
    await pumpThemed(
      tester,
      const GalleryPage(initial: GallerySection.screens),
      reduceMotion: true,
      fullPage: true,
    );
    for (final screen in SampleScreen.values) {
      await tester.tap(find.text(screen.title));
      await tester.pumpAndSettle();
      expect(find.text('Sample data'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('calendar days, months and filters respond', (tester) async {
    setScreen(tester, const Size(390, 1200));
    await open(tester, SampleScreen.calendar);
    expect(find.textContaining('placement interview'), findsOneWidget);
    await tester.tap(find.text('24'));
    await tester.pumpAndSettle();
    expect(find.textContaining('long walk'), findsOneWidget);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('June 2026'), findsOneWidget);
    expect(find.text('31'), findsNothing);

    await open(tester, SampleScreen.achievements);
    await tester.tap(find.text('Unlocked'));
    await tester.pumpAndSettle();
    expect(find.byType(BadgeRow), findsNWidgets(2));
  });

  testWidgets('a mood and the bookmark can be changed before saving', (
    tester,
  ) async {
    setScreen(tester, const Size(390, 1000));
    await open(tester, SampleScreen.preview);
    await tester.tap(find.text('Happy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tired'));
    await tester.pumpAndSettle();
    expect(find.text('Tired'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
    expect(find.byType(AppButton), findsOneWidget);
  });

  testWidgets('touching the mood chart reads the nearest day', (tester) async {
    Future<void> show(Map<int, Mood> moods) => pumpThemed(
      tester,
      SizedBox(
        width: 340,
        child: MoodChart(month: DateTime(2026, 5), moods: moods),
      ),
    );
    final plot = find.descendant(
      of: find.byType(MoodChart),
      matching: find.byType(GestureDetector),
    );
    await show({1: Mood.good, 28: Mood.notGood});
    await tester.tapAt(tester.getTopRight(plot) + const Offset(-4, 20));
    await tester.pump();
    expect(find.text('May 28: Not good'), findsOneWidget);

    await show({});
    await tester.tapAt(tester.getCenter(plot));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Touch a day to see its mood'), findsOneWidget);
  });
}
