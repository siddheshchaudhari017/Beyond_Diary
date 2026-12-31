import 'package:beyond_diary/features/book/paginator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const style = TextStyle(fontSize: 20, height: 1.5);

  List<int> pages(
    String text, {
    double width = 300,
    double height = 300,
    double? first,
    double scale = 1,
  }) => paginate(
    text: text,
    style: style,
    scaler: TextScaler.linear(scale),
    direction: TextDirection.ltr,
    width: width,
    height: height,
    firstHeight: first ?? height,
  );

  double heightOf(String text) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 300);
    return painter.height;
  }

  List<String> cut(String text, List<int> starts) => [
    for (final (index, start) in starts.indexed)
      text.substring(
        start,
        index + 1 < starts.length ? starts[index + 1] : text.length,
      ),
  ];

  final story = [
    for (var part = 0; part < 12; part++)
      List.generate(40 + part, (word) => 'word$part-$word').join(' '),
  ].join('\n\n');

  test('every word is on exactly one page, and every page fits', () {
    final starts = pages(story, first: 120);
    final parts = cut(story, starts);
    expect(starts.length, greaterThan(5));
    expect(parts.join(), story);
    expect(heightOf(parts.first.trimRight()), lessThanOrEqualTo(120));
    for (final part in parts) {
      expect(heightOf(part.trimRight()), lessThanOrEqualTo(300.01));
      expect(part, isNot(startsWith('\n')));
    }
  });

  test('short and empty chapters have one page', () {
    expect(pages(''), [0]);
    expect(pages('One line.'), [0]);
    expect(pages('Ends with a gap.\n\n\n'), [0]);
  });

  test('larger text needs more pages', () {
    expect(pages(story, scale: 2).length, greaterThan(pages(story).length));
  });

  test('a page is found again by its letters', () {
    final starts = pages(story);
    expect(pageAt(starts, 0), 0);
    expect(pageAt(starts, starts[2]), 2);
    expect(pageAt(starts, starts[3] - 1), 2);
    expect(pageAt(starts, 1 << 30), starts.length - 1);
  });

  test('emoji and Hindi are never cut in half', () {
    final text = List.filled(200, '👨‍👩‍👧 आज का दिन अच्छा था।').join(' ');
    final parts = cut(text, pages(text, width: 180));
    expect(parts.join(), text);
    for (final part in parts) {
      expect(part.runes.first, isNot(0x200D));
      expect(part.codeUnitAt(0) & 0xFC00, isNot(0xDC00));
    }
  });
}
