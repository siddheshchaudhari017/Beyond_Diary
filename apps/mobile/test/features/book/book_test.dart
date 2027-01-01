import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/features/book/page_curl.dart';
import 'package:beyond_diary/features/book/reader.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_api.dart';
import '../../support/fake_device.dart';
import '../../support/harness.dart';

void main() {
  late FakeApi api;
  late FakeDevice device;

  String long(String word) =>
      List.generate(260, (index) => '$word$index').join(' ');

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

  Future<void> openBook(WidgetTester tester) async {
    setScreen(tester, const Size(390, 844));
    await pumpApp(tester, api: api, device: device);
    await tap(tester, find.text('Book').last);
  }

  Future<void> read(WidgetTester tester) async {
    await openBook(tester);
    await tap(tester, find.text('Read my book'));
  }

  Future<void> turn(WidgetTester tester, [int times = 1]) async {
    for (var i = 0; i < times; i++) {
      await tap(tester, find.byTooltip('Next page'));
    }
  }

  testWidgets('without entries the book invites to write', (tester) async {
    await openBook(tester);
    expect(find.text('Your life story'), findsOneWidget);
    await tap(tester, find.text('Write an entry'));
    expect(find.text('How was your day?'), findsOneWidget);
  });

  int pagesShown(WidgetTester tester) => int.parse(
    tester
        .widget<StatTile>(
          find.byWidgetPredicate(
            (widget) => widget is StatTile && widget.label == 'Pages',
          ),
        )
        .value,
  );

  testWidgets('the pages are the ones that the reader really has', (
    tester,
  ) async {
    api
      ..addChapter('a', content: long('one'))
      ..addChapter('b', content: 'Short.');
    await openBook(tester);
    final pages = pagesShown(tester);
    expect(pages, greaterThan(2));
    await tap(tester, find.text('Read my book'));
    expect(find.text('1 of $pages'), findsOneWidget);
    await turn(tester, pages - 1);
    expect(find.textContaining('Short.'), findsOneWidget);
    expect(find.text('$pages of $pages'), findsOneWidget);

    // Larger words need more pages, and a longer chapter does too.
    await tap(tester, find.byTooltip('Text and page colour'));
    for (var i = 0; i < 3; i++) {
      await tap(tester, find.byTooltip('Larger text'));
    }
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Back'));
    final larger = pagesShown(tester);
    expect(larger, greaterThan(pages));
    api.chapters.last
      ..['content'] = long('two')
      ..['updatedAt'] = 'v2';
    // The first pull goes back to the top, the second one loads again.
    for (var i = 0; i < 2; i++) {
      await tester.fling(find.text('12% complete'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
    }
    expect(pagesShown(tester), greaterThan(larger));
  });

  testWidgets('without the words the estimate of the server stays', (
    tester,
  ) async {
    api
      ..addChapter('a')
      ..on('biography/chapters', (_) => FakeApi.failure(500, 'INTERNAL'));
    await openBook(tester);
    expect(pagesShown(tester), 2);
  });

  testWidgets('shows the server\'s own numbers', (tester) async {
    api
      ..addChapter('a')
      ..addChapter('b')
      ..addChapter('c');
    await openBook(tester);
    // Three chapters of one page each.
    expect(find.text('3'), findsNWidgets(2));
    expect(find.text('12% complete'), findsOneWidget);
  });

  testWidgets('looks again while pages are being written', (tester) async {
    api
      ..addChapter('a')
      ..writing = true;
    setScreen(tester, const Size(390, 844));
    await pumpApp(tester, api: api);
    await tester.tap(find.text('Book').last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('New pages are being written'), findsOneWidget);
    api
      ..writing = false
      ..addChapter('b');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('New pages are being written'), findsNothing);
    expect(find.text('2'), findsNWidgets(2));
  });

  testWidgets('reads through every page and into the next chapter', (
    tester,
  ) async {
    api
      ..addChapter('a', title: 'First steps', content: long('one'))
      ..addChapter('b', title: 'Second wind', content: 'The end of May.');
    await read(tester);
    expect(find.textContaining('First steps'), findsWidgets);
    expect(find.textContaining('one0 '), findsOneWidget);
    var turns = 0;
    while (find.textContaining('The end of May').evaluate().isEmpty) {
      await turn(tester);
      expect(++turns, lessThan(30));
    }
    expect(turns, greaterThan(1));
    // Back lands on the last page of the first chapter.
    await tap(tester, find.byTooltip('Previous page'));
    expect(find.textContaining('one259'), findsOneWidget);
    expect(find.text('$turns of ${turns + 1}'), findsOneWidget);
  });

  testWidgets('arrow keys turn the page', (tester) async {
    api.addChapter('a', content: long('word'));
    await read(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp('^2 of ')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp('^1 of ')), findsOneWidget);
  });

  testWidgets('opens again at the same words, also in larger text', (
    tester,
  ) async {
    api.addChapter('a', content: long('word'));
    await read(tester);
    await turn(tester, 2);
    String words() => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(PageCurl),
            matching: find.textContaining('word'),
          ),
        )
        .first
        .data!;
    final before = words();
    await tester.pumpWidget(const SizedBox());
    await read(tester);
    expect(words(), before);

    await tap(tester, find.byTooltip('Text and page colour'));
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byTooltip('Larger text'));
      await tester.pumpAndSettle();
    }
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(words(), isNot(before));
    expect(words().split(' '), contains(before.split(' ').first));
  });

  testWidgets('a bookmark is kept, listed and removed', (tester) async {
    api
      ..addChapter('a', title: 'First steps', content: long('one'))
      ..addChapter('b', title: 'Second wind');
    await read(tester);
    await turn(tester);
    await tap(tester, find.byTooltip('Bookmark'));
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);
    // Under the person's own name, so the next one on this phone sees nothing.
    final saved = await SharedPreferences.getInstance();
    expect(saved.getKeys().where((key) => key.startsWith('book-')), {
      'book-marks-unknown',
      'book-place-unknown',
    });
    await turn(tester);
    expect(find.byTooltip('Bookmark'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await read(tester);
    await tap(tester, find.byTooltip('Contents'));
    await tap(tester, find.text('2. Second wind'));
    expect(find.text('Chapter 2'), findsOneWidget);
    await tap(tester, find.byTooltip('Contents'));
    await tap(tester, find.text('1. First steps').last);
    expect(find.textContaining(RegExp('^2 of ')), findsOneWidget);
    await tap(tester, find.byTooltip('Remove bookmark'));
    await tap(tester, find.byTooltip('Contents'));
    expect(
      find.text('Open a page and tap the bookmark to find it here.'),
      findsOneWidget,
    );
  });

  testWidgets('the page colour is kept', (tester) async {
    api.addChapter('a');
    await read(tester);
    await tap(tester, find.byTooltip('Text and page colour'));
    await tap(tester, find.text('Night'));
    await tester.pumpWidget(const SizedBox());
    await read(tester);
    final page = tester.widget<Scaffold>(
      find.descendant(
        of: find.byType(ReaderView),
        matching: find.byType(Scaffold),
      ),
    );
    expect(page.backgroundColor, const Color(0xFF17161F));
  });

  testWidgets('a tap in the middle hides the controls', (tester) async {
    api.addChapter('a');
    await read(tester);
    double opacity() => tester
        .widget<AnimatedOpacity>(
          find
              .ancestor(
                of: find.byTooltip('Contents'),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity;
    expect(opacity(), 1);
    await tester.tapAt(const Offset(195, 600));
    await tester.pumpAndSettle();
    expect(opacity(), 0);
  });

  testWidgets('a chapter that did not load can be tried again', (tester) async {
    api
      ..addChapter('a', content: 'Here it is.')
      ..on(
        'biography/chapters/a',
        (_) => FakeApi.failure(500, 'INTERNAL_ERROR'),
      );
    await read(tester);
    expect(find.text('Could not open this chapter'), findsOneWidget);
    api.on('biography/chapters/a', (_) => (200, api.chapters.single));
    await tap(tester, find.text('Try again'));
    expect(find.text('Here it is.'), findsOneWidget);
  });

  testWidgets('editing saves the user\'s own words', (tester) async {
    api.addChapter('a', content: 'Old words.');
    await read(tester);
    await tap(tester, find.byTooltip('More'));
    await tap(tester, find.text('Edit chapter'));
    await tester.enterText(find.byType(TextField).last, '  ');
    await tap(tester, find.text('Save'));
    expect(find.text('Write a title and some text first'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'My own words.');
    await tap(tester, find.text('Save'));
    expect(find.text('My own words.'), findsOneWidget);
    expect(api.requests.where((r) => r.method == 'PATCH').single.body, {
      'title': 'A new start',
      'content': 'My own words.',
    });
  });

  testWidgets('writing again asks first and warns about own changes', (
    tester,
  ) async {
    api.addChapter('a', edited: true);
    await read(tester);
    Future<void> ask() async {
      await tap(tester, find.byTooltip('More'));
      await tap(tester, find.text('Write again'));
    }

    await ask();
    expect(find.textContaining('You changed this chapter'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(api.sent('biography/regenerate'), isEmpty);
    await ask();
    await tap(tester, find.text('Write again').last);
    expect(api.sent('biography/regenerate').single.body, {'chapterId': 'a'});
  });

  testWidgets('sharing a chapter asks first', (tester) async {
    api.addChapter('a', title: 'Spring', content: 'Warm days.');
    await read(tester);
    await tap(tester, find.byTooltip('More'));
    await tap(tester, find.text('Share'));
    expect(device.shared, isEmpty);
    await tap(tester, find.text('Share').last);
    expect(device.shared, ['Spring\n\nWarm days.']);
  });

  for (final (size, scale) in const [
    (Size(320, 568), 1.0),
    (Size(320, 568), 2.0),
    (Size(844, 390), 1.0),
    (Size(1024, 768), 1.0),
  ]) {
    testWidgets('fits $size at text x$scale and is accessible', (tester) async {
      api.addChapter(
        'a',
        title: 'The long summer in which everything changed for all of us',
        content: long('word'),
      );
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      setScreen(tester, size);
      await pumpApp(tester, api: api);
      await tap(tester, find.text('Book').last);
      await tap(tester, find.text('Read my book'));
      expect(tester.takeException(), isNull);
      final semantics = tester.ensureSemantics();
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
      await turn(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('half a turned page reference image', (tester) async {
    api.addChapter('a', title: 'First steps', content: long('word'));
    await read(tester);
    final finger = await tester.startGesture(const Offset(370, 740));
    await finger.moveTo(const Offset(340, 730));
    await finger.moveTo(const Offset(200, 660));
    await tester.pump();
    await expectLater(
      find.byType(ReaderView),
      matchesGoldenFile('goldens/page_curl.png'),
    );
    await finger.up();
    await tester.pumpAndSettle();
  }, tags: 'golden');
}
