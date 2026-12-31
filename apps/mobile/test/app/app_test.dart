import 'package:beyond_diary/app/app.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/features/shell/app_shell.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/harness.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Finder title(String text) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(text));

  testWidgets('the four tabs open their sections', (tester) async {
    await pumpApp(tester);
    expect(title('Home'), findsOneWidget);
    expect(find.byIcon(AppIcons.homeSelected), findsOneWidget);
    final bar = tester.widget<Scaffold>(
      find
          .descendant(
            of: find.byType(AppShell),
            matching: find.byType(Scaffold),
          )
          .first,
    );
    expect(
      tester.getSize(find.byWidget(bar.bottomNavigationBar!)).height,
      lessThan(80),
    );

    for (final name in ['Journal', 'Book', 'Profile']) {
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
      expect(title(name), findsOneWidget);
    }
    expect(find.byIcon(AppIcons.homeSelected), findsNothing);
  });

  testWidgets('add opens above the tabs and back returns to the same tab', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Journal').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add entry'));
    await tester.pumpAndSettle();
    expect(title('Add entry'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(title('Journal'), findsOneWidget);
  });

  testWidgets('back goes to Home first, then leaves the app', (tester) async {
    var exits = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exits++;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpApp(tester);
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(title('Home'), findsOneWidget);
    expect(exits, 0);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(exits, 1);
  });

  for (final theme in AppThemeChoice.values) {
    testWidgets('${theme.name} tab screen', (tester) async {
      setScreen(tester, const Size(390, 844));
      SharedPreferences.setMockInitialValues({'theme': theme.name});
      await pumpApp(tester);
      await expectLater(
        find.byType(BeyondDiaryApp),
        matchesGoldenFile('goldens/tabs_${theme.name}.png'),
      );
    }, tags: 'golden');
  }

  testWidgets('TC-25: the chosen theme survives a restart', (tester) async {
    AppColors shown() => tester.element(find.byType(AppBar).last).colors;

    await pumpApp(tester);
    expect(shown(), AppColors.cartoon);
    await tester.tap(find.text('Design gallery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(shown(), AppColors.dark);

    await pumpApp(tester);
    expect(title('Home'), findsOneWidget);
    expect(shown(), AppColors.dark);
  });

  testWidgets('an unknown saved theme falls back to Cartoon', (tester) async {
    SharedPreferences.setMockInitialValues({'theme': 'removed'});
    await pumpApp(tester);
    expect(tester.element(find.byType(AppBar).last).colors, AppColors.cartoon);
  });

  testWidgets('tabs fit a small phone with large text', (tester) async {
    setScreen(tester, const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
