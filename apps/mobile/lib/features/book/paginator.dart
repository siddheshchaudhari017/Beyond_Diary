import 'package:flutter/painting.dart';

/// Divides a chapter into pages that fit the screen. Returns the first letter
/// of every page; there is always at least one.
List<int> paginate({
  required String text,
  required TextStyle style,
  required TextScaler scaler,
  required TextDirection direction,
  required double width,
  required double height,
  required double firstHeight,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: direction,
    textScaler: scaler,
  )..layout(maxWidth: width);
  final starts = [0];
  var room = firstHeight;
  var at = 0;
  for (final line in painter.computeLineMetrics()) {
    if (at >= text.length) break;
    final start = at;
    final end = painter.getLineBoundary(TextPosition(offset: at)).end;
    at = end > start ? end : start + 1;
    // The line break belongs to the line it ends.
    if (end > start && end < text.length && text[end] == '\n') at++;
    final blank = text.substring(start, end).trim().isEmpty;
    if (line.height > room) {
      // A page never starts with an empty line.
      if (blank) continue;
      starts.add(start);
      room = height;
    }
    room -= line.height;
  }
  painter.dispose();
  return starts;
}

/// The page that shows [offset].
int pageAt(List<int> starts, int offset) =>
    starts.lastIndexWhere((start) => start <= offset).clamp(0, starts.length);
