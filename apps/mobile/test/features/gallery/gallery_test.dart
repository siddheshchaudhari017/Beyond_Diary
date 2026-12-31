import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/core/design/components/app_images.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/features/gallery/gallery_fixtures.dart';
import 'package:beyond_diary/features/gallery/gallery_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/harness.dart';

void main() {
  for (final theme in AppThemeChoice.values) {
    for (final section in GallerySection.values) {
      final name = '${theme.name} ${section.name}';
      final page = GalleryPage(initial: section);

      for (final (size, scale) in const [
        (Size(320, 568), 1.0),
        (Size(320, 568), 2.0),
        (Size(1024, 768), 1.0),
      ]) {
        testWidgets('$name fits ${size.width} wide at text x$scale', (
          tester,
        ) async {
          setScreen(tester, size);
          await pumpThemed(
            tester,
            page,
            theme: theme,
            textScale: scale,
            fullPage: true,
          );
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('$name is accessible', (tester) async {
        setScreen(tester, const Size(390, 1500));
        final semantics = tester.ensureSemantics();
        await pumpThemed(tester, page, theme: theme, fullPage: true);
        // Lets the field's error message finish fading in.
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });

      testWidgets('$name reference image', (tester) async {
        setScreen(tester, const Size(390, 1000));
        await pumpThemed(tester, page, theme: theme, fullPage: true);
        await loadArt(tester);
        await tester.pump(const Duration(milliseconds: 400));
        await expectLater(
          find.byType(GalleryPage),
          matchesGoldenFile('goldens/${theme.name}_${section.name}.png'),
        );
      }, tags: 'golden');
    }
  }

  testWidgets('long names and extreme values do not overflow', (tester) async {
    setScreen(tester, const Size(320, 568));
    await pumpThemed(
      tester,
      AppPage(
        title: GalleryFixtures.longName,
        children: [
          const AppAvatar(name: GalleryFixtures.longName),
          const StreakCard(days: 36500, message: GalleryFixtures.longName),
          const LevelCard(
            level: 9999,
            title: GalleryFixtures.longName,
            xp: 99999999,
            xpGoal: 100000000,
          ),
          AppListRow(
            label: GalleryFixtures.longName,
            value: GalleryFixtures.longName,
            onTap: () {},
          ),
        ],
      ),
      textScale: 2,
      fullPage: true,
    );
    expect(tester.takeException(), isNull);
  });
}
