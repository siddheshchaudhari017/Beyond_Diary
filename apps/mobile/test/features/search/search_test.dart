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

  FakeReply found(int count, {String mode = 'semantic'}) => (
    200,
    {
      'mode': mode,
      'results': [
        for (var i = 0; i < count; i++)
          {
            'entryId': 'e$i',
            'entryDate': '2026-05-2$i',
            'title': 'Proud day $i',
            'snippet': 'I felt proud $i',
            'mood': 'happy',
            'category': 'achievement',
            'score': 0.8,
          },
      ],
    },
  );

  Future<void> open(WidgetTester tester) async {
    setScreen(tester, const Size(390, 844));
    await pumpApp(tester, api: api);
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
  }

  testWidgets('sends the question once and opens what was found', (
    tester,
  ) async {
    api
      ..addEntry('e1', title: 'The whole proud day')
      ..on('search', (_) => found(2));
    await open(tester);
    await search(tester, '  when was I proud? ');
    expect(api.sent('search').single.body, {
      'query': 'when was I proud?',
      'limit': 30,
    });
    expect(find.text('2 entries found'), findsOneWidget);
    expect(find.textContaining('exact words'), findsNothing);
    await tester.tap(find.byType(EntryCard).last);
    await tester.pumpAndSettle();
    expect(find.text('The whole proud day'), findsWidgets);
  });

  testWidgets('says when only words were compared', (tester) async {
    api.on('search', (_) => found(1, mode: 'keyword_fallback'));
    await open(tester);
    await tester.tap(find.text('Time with my family'));
    await tester.pumpAndSettle();
    expect(find.text('1 entry found'), findsOneWidget);
    expect(find.textContaining('Only exact words'), findsOneWidget);
  });

  testWidgets('blank asks nothing, no result and failure are explained', (
    tester,
  ) async {
    api.on('search', (_) => found(0));
    await open(tester);
    await search(tester, '   ');
    expect(api.sent('search'), isEmpty);
    await search(tester, 'moon');
    expect(find.text('Nothing found'), findsOneWidget);
    api.offline = true;
    await search(tester, 'sun');
    expect(find.text('The search did not work'), findsOneWidget);
    api.offline = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
  });
}
