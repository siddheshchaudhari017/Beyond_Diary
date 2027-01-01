import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_images.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/design/components/entry_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/harness.dart';

void main() {
  for (final theme in AppThemeChoice.values) {
    group(theme.name, () {
      testWidgets('button runs once while its work is pending', (tester) async {
        var calls = 0;
        final work = Completer<void>();
        await pumpThemed(
          tester,
          AppButton(
            label: 'Save',
            onPressed: () {
              calls++;
              return work.future;
            },
          ),
          theme: theme,
        );
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pump();
        expect(calls, 1);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        work.complete();
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        await tester.tap(find.text('Save'));
        expect(calls, 2);
        await tester.pumpAndSettle();
      });

      testWidgets('disabled button says so and does nothing', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpThemed(
          tester,
          const AppButton(label: 'Save', onPressed: null),
          theme: theme,
        );
        final data = tester.getSemantics(find.byType(AppButton));
        expect(data.flagsCollection.isEnabled, Tristate.isFalse);
        semantics.dispose();
      });

      testWidgets('field shows its label, error and password switch', (
        tester,
      ) async {
        await pumpThemed(
          tester,
          const AppTextField(
            label: 'Password',
            errorText: 'Use at least 8 characters',
            isPassword: true,
          ),
          theme: theme,
        );
        expect(find.text('Password'), findsOneWidget);
        expect(find.text('Use at least 8 characters'), findsOneWidget);
        bool hidden() =>
            tester.widget<EditableText>(find.byType(EditableText)).obscureText;
        expect(hidden(), isTrue);
        await tester.tap(find.byTooltip('Show password'));
        await tester.pump();
        expect(hidden(), isFalse);
      });

      testWidgets('cards, rows and chips respond to taps', (tester) async {
        final taps = <String>[];
        await pumpThemed(
          tester,
          Column(
            children: [
              AppCard(onTap: () => taps.add('card'), child: const Text('Card')),
              AppListRow(label: 'Row', onTap: () => taps.add('row')),
              AppChoiceChips(
                options: const {1: 'One', 2: 'Two'},
                selected: 1,
                onSelected: (value) => taps.add('chip $value'),
              ),
            ],
          ),
          theme: theme,
        );
        for (final label in ['Card', 'Row', 'Two']) {
          await tester.tap(find.text(label));
        }
        expect(taps, ['card', 'row', 'chip 2']);
        await tester.pumpAndSettle();
      });

      testWidgets('error view retries', (tester) async {
        var retries = 0;
        await pumpThemed(
          tester,
          AppStatusView.error(
            title: 'Could not load',
            onRetry: () async => retries++,
          ),
          theme: theme,
        );
        await tester.tap(find.text('Try again'));
        await tester.pumpAndSettle();
        expect(retries, 1);
      });

      testWidgets('keyboard focus is visible on a button', (tester) async {
        await pumpThemed(
          tester,
          AppButton(label: 'Save', onPressed: () => null),
          theme: theme,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(
          Focus.of(tester.element(find.text('Save'))).hasPrimaryFocus,
          isTrue,
        );
      });
    });
  }

  testWidgets('button recovers when its work fails', (tester) async {
    await pumpThemed(
      tester,
      AppButton(
        label: 'Save',
        onPressed: () => Future<void>.error(StateError('offline')),
      ),
    );
    // The error still reaches the app's error reporting; it is not swallowed.
    final errors = <Object>[];
    await runZonedGuarded(
      () => tester.tap(find.text('Save')),
      (error, _) => errors.add(error),
    );
    await tester.pumpAndSettle();
    expect(errors.single, isStateError);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('screen reader hears state, not only colour', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpThemed(
      tester,
      const Column(
        children: [
          GoalCard(label: '1 entry logged', done: true),
          BadgeRow(
            name: 'Early Bird',
            description: 'Write before 8 AM',
            current: 0,
            goal: 1,
            unlocked: false,
          ),
        ],
      ),
    );
    expect(find.bySemanticsLabel(RegExp('Done')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Locked')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('date marker leads in both text directions', (tester) async {
    for (final direction in TextDirection.values) {
      await pumpThemed(
        tester,
        EntryCard(date: DateTime(2026, 5, 25), title: 'Walk', onTap: () {}),
        direction: direction,
      );
      final marker = tester.getCenter(find.text('25')).dx;
      final title = tester.getCenter(find.text('Walk')).dx;
      expect(marker < title, direction == TextDirection.ltr);
    }
  });

  testWidgets('reduced motion removes chip animation', (tester) async {
    for (final reduce in [true, false]) {
      await pumpThemed(
        tester,
        AppChoiceChips(
          options: const {1: 'One'},
          selected: 1,
          onSelected: (_) {},
        ),
        reduceMotion: reduce,
      );
      final duration = tester
          .widget<AnimatedContainer>(find.byType(AnimatedContainer))
          .duration;
      expect(duration == Duration.zero, reduce);
    }
  });

  testWidgets('missing and broken pictures keep their space', (tester) async {
    for (final image in [
      null,
      MemoryImage(Uint8List.fromList([1, 2])),
    ]) {
      await pumpThemed(
        tester,
        SizedBox(
          width: 320,
          child: AppImage(image: image, description: 'A'),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AppImage)), const Size(320, 180));
    }
  });

  testWidgets('avatar copes with empty and emoji names', (tester) async {
    await pumpThemed(tester, const AppAvatar(name: '  '));
    expect(find.text('?'), findsOneWidget);
    await pumpThemed(tester, const AppAvatar(name: '👩‍🎓 Aanya'));
    expect(find.text('👩‍🎓'), findsOneWidget);
  });

  testWidgets('progress accepts zero goals and overshoot', (tester) async {
    await pumpThemed(
      tester,
      const Column(
        children: [
          AppProgressBar(current: 1, goal: 0),
          AppProgressBar(current: 900, goal: 500),
        ],
      ),
    );
    final values = tester
        .widgetList<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        )
        .map((bar) => bar.value);
    expect(values, [0, 1]);
  });

  for (final size in const [Size(320, 568), Size(568, 320)]) {
    testWidgets('keyboard leaves field and button reachable at $size', (
      tester,
    ) async {
      setScreen(tester, size);
      final keyboard = size.height * 0.45;
      var saved = false;
      await pumpThemed(
        tester,
        AppPage(
          title: 'Sign up',
          action: AppButton(
            label: 'Create account',
            onPressed: () {
              saved = true;
              return null;
            },
          ),
          children: const [
            AppTextField(label: 'Name'),
            AppTextField(label: 'Email'),
            AppTextField(label: 'Password', isPassword: true),
          ],
        ),
        fullPage: true,
      );
      await tester.ensureVisible(find.byType(EditableText).last);
      await tester.tap(find.byType(EditableText).last);
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();
      final visibleBottom = size.height - keyboard;
      expect(
        tester.getRect(find.byType(EditableText).last).bottom,
        lessThanOrEqualTo(visibleBottom),
      );

      await tester.ensureVisible(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(AppButton)).bottom,
        lessThanOrEqualTo(visibleBottom),
      );
      await tester.tap(find.text('Create account'));
      expect(saved, isTrue);
      await tester.pumpAndSettle();
    });
  }
}
