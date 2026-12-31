import 'package:beyond_diary/features/book/page_curl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/harness.dart';

/// The area of a polygon (shoelace).
double area(List<Offset> shape) {
  var sum = 0.0;
  for (var i = 0; i < shape.length; i++) {
    final (a, b) = (shape[i], shape[(i + 1) % shape.length]);
    sum += a.dx * b.dy - b.dx * a.dy;
  }
  return sum.abs() / 2;
}

void main() {
  const size = Size(300, 400);

  group('the fold', () {
    test('puts the corner under the finger and loses no paper', () {
      const corner = Offset(300, 400);
      for (final finger in const [
        Offset(250, 380),
        Offset(60, 300),
        Offset(-120, 390),
        Offset(-300, 400),
      ]) {
        final fold = PageFold(size, corner, finger);
        expect((fold.reflect(corner) - finger).distance, lessThan(1e-6));
        expect(area(fold.lying) + area(fold.lifted), closeTo(120000, 1e-3));
        expect(area(fold.flap), closeTo(area(fold.lifted), 1e-3));
        final moved = MatrixUtils.transformPoint(fold.mirror, corner);
        expect((moved - finger).distance, lessThan(1e-3));
      }
    });

    test('is flat at rest and gone when fully turned', () {
      expect(
        PageFold(size, const Offset(300, 0), const Offset(300, 0)).flat,
        isTrue,
      );
      final turned = PageFold(
        size,
        const Offset(300, 0),
        const Offset(-300, 0),
      );
      expect(area(turned.lying), closeTo(0, 1e-6));
    });
  });

  group('turning', () {
    late List<bool> turns;
    late int middle;

    Future<void> open(
      WidgetTester tester, {
      bool first = false,
      bool last = false,
      bool reduceMotion = false,
    }) async {
      turns = [];
      middle = 0;
      await pumpThemed(
        tester,
        SizedBox.fromSize(
          size: size,
          child: PageCurl(
            paper: Colors.white,
            page: const Text('now'),
            next: last ? null : const Text('after'),
            previous: first ? null : const Text('before'),
            onTurn: turns.add,
            onMiddleTap: () => middle++,
          ),
        ),
        reduceMotion: reduceMotion,
      );
    }

    Offset at(WidgetTester tester, double x, [double y = 0.8]) =>
        tester.getTopLeft(find.byType(PageCurl)) +
        Offset(size.width * x, size.height * y);

    testWidgets('follows taps at the sides and in the middle', (tester) async {
      await open(tester);
      await tester.tapAt(at(tester, 0.9));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(turns, isEmpty, reason: 'the page is still in the air');
      expect(find.text('after'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(turns, [true]);
      await tester.tapAt(at(tester, 0.1));
      await tester.pumpAndSettle();
      expect(turns, [true, false]);
      await tester.tapAt(at(tester, 0.5));
      await tester.pumpAndSettle();
      expect(turns, hasLength(2));
      expect(middle, 1);
    });

    testWidgets('a long drag turns, a short one falls back', (tester) async {
      await open(tester);
      Future<void> drag(double from, double to) async {
        final finger = await tester.startGesture(at(tester, from));
        for (var step = 1; step <= 20; step++) {
          await finger.moveTo(at(tester, from + (to - from) * step / 20));
          await tester.pump(const Duration(milliseconds: 60));
        }
        await tester.pump(const Duration(milliseconds: 300));
        await finger.up();
        await tester.pumpAndSettle();
      }

      await drag(0.95, 0.85);
      expect(turns, isEmpty);
      await drag(0.95, 0.1);
      expect(turns, [true]);
      await drag(0.05, 0.15);
      expect(turns, [true]);
      await drag(0.05, 0.9);
      expect(turns, [true, false]);
    });

    testWidgets('a quick flick turns', (tester) async {
      await open(tester);
      await tester.flingFrom(at(tester, 0.9), const Offset(-60, 0), 1200);
      await tester.pumpAndSettle();
      expect(turns, [true]);
      await tester.flingFrom(at(tester, 0.2), const Offset(60, 0), 1200);
      await tester.pumpAndSettle();
      expect(turns, [true, false]);
    });

    testWidgets('stops at the covers', (tester) async {
      await open(tester, first: true, last: true);
      await tester.flingFrom(at(tester, 0.9), const Offset(-60, 0), 1200);
      await tester.tapAt(at(tester, 0.05));
      await tester.pumpAndSettle();
      expect(turns, isEmpty);
    });

    testWidgets('reduced motion turns at once', (tester) async {
      await open(tester, reduceMotion: true);
      await tester.tapAt(at(tester, 0.9));
      await tester.pump();
      expect(turns, [true]);
      await tester.flingFrom(at(tester, 0.2), const Offset(60, 0), 1200);
      await tester.pump();
      expect(turns, [true, false]);
    });
  });
}
