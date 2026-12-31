import 'package:beyond_diary/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('starts with the product name and tagline', (tester) async {
    await tester.pumpWidget(const BeyondDiaryApp());

    expect(find.text('Beyond Diary'), findsOneWidget);
    expect(find.text("Don't Just Record Life. Relive It."), findsOneWidget);
  });
}
