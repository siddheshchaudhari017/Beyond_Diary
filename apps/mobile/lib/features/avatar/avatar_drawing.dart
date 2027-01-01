import 'dart:typed_data';
import 'dart:ui';

import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_painter.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The character sitting with a book, as a picture for the cover of the PDF.
/// The server cannot draw characters. Replaced in tests.
final characterDrawingProvider = Provider<Future<Uint8List> Function(Avatar)>(
  (_) => _draw,
);

/// Sharp at 300 dots per inch on the printed cover.
const _scale = 3.1;

Future<Uint8List> _draw(Avatar avatar) async {
  final part = seatedPart(avatar);
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(_scale)
    ..translate(-part.left, -part.top);
  paintAvatar(canvas, avatar, readingPose);
  final image = await recorder.endRecording().toImage(
    (part.width * _scale).round(),
    (part.height * _scale).round(),
  );
  try {
    final data = await image.toByteData(format: ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
