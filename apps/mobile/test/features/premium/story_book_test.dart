import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/premium/premium_card.dart';
import 'package:beyond_diary/features/premium/story_book.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/harness.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    StoryBookState state, {
    String author = 'Aanya Sharma',
    String months = 'May 2026 – January 2027',
    bool still = false,
  }) => pumpThemed(
    tester,
    Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: PremiumPanel(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: StoryBook(
            title: 'My Life Story',
            author: author,
            months: months,
            avatar: Avatar.standardFemale,
            state: state,
          ),
        ),
      ),
    ),
    reduceMotion: still,
  );

  testWidgets('opens while the file is made and closes when it is ready', (
    tester,
  ) async {
    setScreen(tester, const Size(390, 600));
    final cover = find.byType(BookCover);
    await show(tester, StoryBookState.waiting);
    expect(cover, findsOneWidget);
    await show(tester, StoryBookState.making);
    await tester.pumpAndSettle();
    expect(cover, findsNothing);
    await show(tester, StoryBookState.ready);
    await tester.pumpAndSettle();
    expect(cover, findsOneWidget);
  });

  testWidgets('moves for ever only when motion is allowed', (tester) async {
    AppMotion.endless = true;
    addTearDown(() => AppMotion.endless = false);
    setScreen(tester, const Size(320, 600));
    await show(tester, StoryBookState.making);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isTrue);
    await show(tester, StoryBookState.making, still: true);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    // Lies open at once.
    expect(find.byType(BookCover), findsNothing);
  });

  testWidgets('long and missing words fit on the cover', (tester) async {
    setScreen(tester, const Size(320, 600));
    await show(
      tester,
      StoryBookState.waiting,
      author: 'Maximiliane Alexandra von Hohenzollern-Sigmaringen',
    );
    await show(tester, StoryBookState.waiting, author: '', months: '');
    expect(tester.takeException(), isNull);
  });

  for (final (name, state, wait) in const [
    ('waiting', StoryBookState.waiting, 900),
    ('making', StoryBookState.making, 1500),
    ('ready', StoryBookState.ready, 1900),
  ]) {
    testWidgets('$name reference image', (tester) async {
      AppMotion.endless = true;
      addTearDown(() => AppMotion.endless = false);
      setScreen(tester, const Size(390, 420));
      await show(tester, state);
      await tester.runAsync(
        () => precacheImage(
          BookCover.art,
          tester.element(find.byType(StoryBook)),
        ),
      );
      for (var i = 0; i < wait; i += 100) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(
        find.byType(PremiumPanel),
        matchesGoldenFile('goldens/story_book_$name.png'),
      );
    }, tags: 'golden');
  }
}
