import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:flutter/widgets.dart';

enum _Eyes { open, wide, half, smiling, resting }

enum _Mouth { laugh, smile, soft, flat, wavy, frown, teeth, yawn }

enum _Extra { none, sparks, heart, thought, sleep, tear, sweat, steam }

typedef _Face = ({
  _Eyes eyes,
  _Mouth mouth,

  /// How far the inner ends of the eyebrows rise. Negative looks angry.
  double worry,
  double browLift,
  Offset look,
  _Extra extra,
});

_Face _faceOf(Feeling? feeling) => switch (feeling) {
  Feeling.happy => (
    eyes: _Eyes.open,
    mouth: _Mouth.laugh,
    worry: 0,
    browLift: 2,
    look: const Offset(1.5, 0),
    extra: _Extra.sparks,
  ),
  Feeling.excited => (
    eyes: _Eyes.wide,
    mouth: _Mouth.laugh,
    worry: 0,
    browLift: 5,
    look: const Offset(1, 0),
    extra: _Extra.sparks,
  ),
  Feeling.grateful => (
    eyes: _Eyes.smiling,
    mouth: _Mouth.smile,
    worry: 1,
    browLift: 2,
    look: Offset.zero,
    extra: _Extra.heart,
  ),
  Feeling.calm => (
    eyes: _Eyes.resting,
    mouth: _Mouth.soft,
    worry: 0,
    browLift: 0,
    look: Offset.zero,
    extra: _Extra.none,
  ),
  Feeling.reflective => (
    eyes: _Eyes.open,
    mouth: _Mouth.flat,
    worry: 2,
    browLift: 2,
    look: const Offset(2, -3),
    extra: _Extra.thought,
  ),
  Feeling.tired => (
    eyes: _Eyes.half,
    mouth: _Mouth.yawn,
    worry: 2,
    browLift: -1,
    look: const Offset(0, 1),
    extra: _Extra.sleep,
  ),
  Feeling.sad => (
    eyes: _Eyes.open,
    mouth: _Mouth.frown,
    worry: 5,
    browLift: 0,
    look: const Offset(0, 2.5),
    extra: _Extra.tear,
  ),
  Feeling.stressed => (
    eyes: _Eyes.wide,
    mouth: _Mouth.wavy,
    worry: 4,
    browLift: 1,
    look: const Offset(1, 0),
    extra: _Extra.sweat,
  ),
  Feeling.angry => (
    eyes: _Eyes.open,
    mouth: _Mouth.teeth,
    worry: -5,
    browLift: -4,
    look: const Offset(1.5, 0),
    extra: _Extra.steam,
  ),
  null => (
    eyes: _Eyes.open,
    mouth: _Mouth.smile,
    worry: 0,
    browLift: 1,
    look: const Offset(2, 0),
    extra: _Extra.none,
  ),
};

/// Everything that makes one face, to compare it with another.
@visibleForTesting
String faceNameForTest(Feeling? feeling) => '${_faceOf(feeling)}';

/// Draws the boy from the waist up, pointing to the right, in a space of
/// [size]. He is drawn and not a picture, so one boy can wear every feeling.
///
/// [time] runs from 0 to 1 and starts again. [change] goes from 0 to 1 while
/// he moves to another day.
void paintJourneyBoy(
  Canvas canvas, {
  required Feeling? feeling,
  double time = 0,
  double change = 0,
}) => _Boy(canvas, _faceOf(feeling), feeling, time, change).paint();

const journeyBoySize = Size(140, 275);

class _Boy {
  _Boy(this.canvas, this.face, this.feeling, this.time, this.change);

  final Canvas canvas;
  final _Face face;
  final Feeling? feeling;
  final double time;
  final double change;

  static Paint _fill(Color color) => Paint()..color = color;
  static Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final _outline = _line(BoyColors.ink, 2.4);

  /// A wave that fits [times] whole turns into one round of the clock.
  double _wave(int times, [double shift = 0]) =>
      sin((time * times + shift) * 2 * pi);

  void _shape(Path path, Color color) => canvas
    ..drawPath(path, _fill(color))
    ..drawPath(path, _outline);

  void paint() {
    final low = feeling == Feeling.sad || feeling == Feeling.tired;
    final hop = feeling == Feeling.excited ? -5 * _wave(12).abs() : 0.0;
    // Steps while the road moves below him.
    final step = -6 * sin(change * pi).abs();
    canvas
      ..save()
      ..translate(
        feeling == Feeling.angry || feeling == Feeling.stressed
            ? _wave(60) * 0.5
            : 0,
        hop + step,
      );
    _body(low);
    final breath = _wave(4) * 0.9;
    canvas
      ..save()
      ..translate(70, 112 + breath + (low ? 4 : 0))
      ..rotate((low ? 0.09 : 0) + _wave(2, 0.2) * 0.02)
      ..translate(-70, -112);
    _head();
    canvas.restore();
    _extras();
    canvas.restore();
  }

  void _body(bool low) {
    final breath = _wave(4) * 0.8;
    final drop = low ? 4.0 : 0.0;

    // The arm on his other side hangs down.
    final torso = Path()
      ..moveTo(48, 122 + drop + breath)
      ..quadraticBezierTo(25, 126 + drop + breath, 20, 150 + drop)
      ..quadraticBezierTo(10, 190, 11, 232)
      ..lineTo(14, 275)
      ..lineTo(110, 275)
      ..lineTo(108, 170)
      ..quadraticBezierTo(112, 130 + drop + breath, 92, 122 + drop + breath)
      ..close();
    _shape(torso, BoyColors.hoodie);
    canvas
      ..drawPath(
        Path()
          ..moveTo(36, 160 + drop)
          ..quadraticBezierTo(31, 200, 36, 240),
        _line(BoyColors.ink, 2),
      )
      ..drawPath(
        Path()
          ..moveTo(26, 150 + drop)
          ..quadraticBezierTo(19, 180, 18, 210),
        _line(BoyColors.hoodieLight, 2.4),
      );

    // A crown on the chest.
    final crown = Path()
      ..moveTo(67, 177 + drop)
      ..lineTo(65, 163 + drop)
      ..lineTo(71, 169 + drop)
      ..lineTo(76, 159 + drop)
      ..lineTo(81, 169 + drop)
      ..lineTo(87, 163 + drop)
      ..lineTo(85, 177 + drop)
      ..close();
    canvas.drawPath(crown, _line(BoyColors.white, 1.9));

    // Neck, hood and strings.
    canvas.drawRect(
      Rect.fromLTRB(59, 104, 81, 128 + drop),
      _fill(BoyColors.skinShade),
    );
    final hood = Path()
      ..moveTo(56, 112 + drop)
      ..quadraticBezierTo(36, 113 + drop, 36, 126 + drop)
      ..quadraticBezierTo(46, 141 + drop, 70, 146 + drop)
      ..quadraticBezierTo(94, 141 + drop, 103, 126 + drop)
      ..quadraticBezierTo(103, 113 + drop, 84, 112 + drop)
      ..quadraticBezierTo(84, 128 + drop, 70, 135 + drop)
      ..quadraticBezierTo(57, 128 + drop, 56, 112 + drop)
      ..close();
    _shape(hood, BoyColors.hoodieLight);
    for (final x in [62.0, 78.0]) {
      canvas.drawLine(
        Offset(x, 143 + drop),
        Offset(x + (x < 70 ? -1 : 1), 156 + drop),
        _line(BoyColors.white, 1.7),
      );
    }

    // The pointing arm swings from the shoulder.
    canvas
      ..save()
      ..translate(94, 146 + drop)
      ..rotate(_wave(6) * 0.05 + (low ? 0.16 : 0) - sin(change * pi) * 0.25)
      ..translate(-94, -146);
    const from = Offset(94, 147);
    const to = Offset(114, 133);
    canvas
      ..drawLine(from, to, _line(BoyColors.ink, 28))
      ..drawLine(from, to, _line(BoyColors.hoodie, 23.6))
      ..drawLine(
        const Offset(119, 119),
        const Offset(129, 135),
        _line(BoyColors.ink, 7),
      )
      ..drawLine(
        const Offset(119.5, 120),
        const Offset(128.5, 134),
        _line(BoyColors.hoodieLight, 3.6),
      );
    final hand = Path()
      ..addOval(Rect.fromCircle(center: const Offset(129, 122), radius: 7.4));
    canvas
      ..drawLine(
        const Offset(131, 118),
        const Offset(143, 109),
        _line(BoyColors.ink, 8.6),
      )
      ..drawLine(
        const Offset(127, 118),
        const Offset(126, 111),
        _line(BoyColors.ink, 8),
      )
      ..drawPath(hand, _outline)
      ..drawPath(hand, _fill(BoyColors.skin))
      ..drawLine(
        const Offset(127, 118),
        const Offset(126, 111),
        _line(BoyColors.skin, 4.4),
      )
      ..drawLine(
        const Offset(131, 118),
        const Offset(143, 109),
        _line(BoyColors.skin, 4.8),
      );
    for (final y in [121.0, 125.0]) {
      canvas.drawLine(
        Offset(131, y),
        Offset(135, y + 0.6),
        _line(BoyColors.ink, 1.3),
      );
    }
    canvas.restore();
  }

  void _head() {
    // Ears, then the face over them.
    final leftEar = Path()..addOval(const Rect.fromLTRB(13.5, 73.5, 36, 98));
    final rightEar = Path()..addOval(const Rect.fromLTRB(96, 73, 108, 93));
    _shape(leftEar, BoyColors.skin);
    _shape(rightEar, BoyColors.skin);
    canvas.drawPath(
      Path()
        ..moveTo(20.5, 82)
        ..quadraticBezierTo(27, 79, 27, 89),
      _line(BoyColors.skinShade, 2.6),
    );
    final cheeks = Path()
      ..moveTo(33, 50)
      ..lineTo(33, 86)
      ..quadraticBezierTo(37, 104, 53, 112)
      ..quadraticBezierTo(70, 119, 86, 112)
      ..quadraticBezierTo(101, 101, 101, 78)
      ..lineTo(101, 44)
      ..lineTo(70, 30)
      ..close();
    _shape(cheeks, BoyColors.skin);

    final blush = _fill(
      (feeling == Feeling.angry ? BoyColors.flush : BoyColors.cheek).withValues(
        alpha: feeling == Feeling.angry ? 0.5 : 0.32,
      ),
    );
    canvas
      ..drawOval(const Rect.fromLTRB(41, 83, 57, 93), blush)
      ..drawOval(const Rect.fromLTRB(82, 83, 97, 93), blush);

    _eyes();
    _brows();
    canvas.drawPath(
      Path()
        ..moveTo(75, 77)
        ..lineTo(79, 82)
        ..lineTo(75.5, 85),
      _line(BoyColors.ink, 1.7),
    );
    _mouth();
    _hair();
  }

  void _eyes() {
    // Closes for a moment, three times in each round of the clock.
    final blink = (time * 3) % 1 > 0.975;
    for (final x in [54.0, 87.0]) {
      final centre = Offset(x, 75);
      final eyes = blink && face.eyes != _Eyes.smiling
          ? _Eyes.resting
          : face.eyes;
      switch (eyes) {
        case _Eyes.smiling:
          canvas.drawArc(
            Rect.fromCenter(
              center: centre.translate(0, 3),
              width: 15,
              height: 14,
            ),
            1.08 * pi,
            0.84 * pi,
            false,
            _line(BoyColors.ink, 2.8),
          );
        case _Eyes.resting:
          canvas.drawArc(
            Rect.fromCenter(center: centre, width: 15, height: 9),
            0.05 * pi,
            0.9 * pi,
            false,
            _line(BoyColors.ink, 2.8),
          );
        case _Eyes.open || _Eyes.wide || _Eyes.half:
          final grown = eyes == _Eyes.wide ? 1.14 : 1.0;
          final white = Rect.fromCenter(
            center: centre,
            width: 16 * grown,
            height: 18.5 * grown,
          );
          canvas
            ..drawOval(white, _fill(BoyColors.white))
            ..save()
            ..clipPath(Path()..addOval(white));
          final pupil = centre + face.look + Offset(_wave(2) * 0.6, 0);
          canvas
            ..drawOval(
              Rect.fromCenter(center: pupil, width: 9.6, height: 12.6),
              _fill(BoyColors.ink),
            )
            ..drawCircle(
              pupil + const Offset(1.4, -3),
              1.9,
              _fill(BoyColors.white),
            );
          if (feeling == Feeling.sad) {
            canvas.drawCircle(
              pupil + const Offset(-1.6, 3),
              1.3,
              _fill(BoyColors.white),
            );
          }
          if (eyes == _Eyes.half) {
            canvas
              ..drawRect(
                Rect.fromLTRB(x - 10, 60, x + 10, 76),
                _fill(BoyColors.skin),
              )
              ..drawLine(
                Offset(x - 8, 76),
                Offset(x + 8, 76),
                _line(BoyColors.ink, 2.4),
              );
          }
          canvas.restore();
          if (eyes != _Eyes.half) {
            canvas.drawArc(
              white,
              1.06 * pi,
              0.9 * pi,
              false,
              _line(BoyColors.ink, 2.2),
            );
          }
      }
    }
  }

  void _brows() {
    final brow = _line(BoyColors.ink, 4.4);
    final y = 57 - face.browLift;
    canvas
      ..drawPath(
        Path()
          ..moveTo(45, y + 1.5 + face.worry * 0.5)
          ..quadraticBezierTo(51, y - 3, 59, y - 1 - face.worry),
        brow,
      )
      ..drawPath(
        Path()
          ..moveTo(83, y - 1 - face.worry)
          ..quadraticBezierTo(90, y - 3, 95, y + 2 + face.worry * 0.5),
        brow,
      );
  }

  void _mouth() {
    final ink = _line(BoyColors.ink, 2.4);
    switch (face.mouth) {
      case _Mouth.laugh:
        final open = 1 + 0.06 * _wave(8);
        final mouth = Path()
          ..moveTo(57, 91)
          ..quadraticBezierTo(69, 94, 81, 91)
          ..quadraticBezierTo(81, 91 + 16 * open, 69, 91 + 16 * open)
          ..quadraticBezierTo(57, 91 + 16 * open, 57, 91)
          ..close();
        canvas
          ..drawPath(mouth, _fill(BoyColors.mouth))
          ..save()
          ..clipPath(mouth)
          ..drawRect(
            const Rect.fromLTRB(55, 88, 83, 96),
            _fill(BoyColors.white),
          )
          ..drawOval(
            const Rect.fromLTRB(61, 100, 78, 113),
            _fill(BoyColors.tongue),
          )
          ..restore()
          ..drawPath(mouth, ink);
      case _Mouth.smile:
        canvas.drawPath(
          Path()
            ..moveTo(58, 93)
            ..quadraticBezierTo(69, 105, 81, 92),
          ink,
        );
      case _Mouth.soft:
        canvas.drawPath(
          Path()
            ..moveTo(62, 95)
            ..quadraticBezierTo(70, 100, 78, 94.5),
          ink,
        );
      case _Mouth.flat:
        canvas.drawLine(const Offset(63, 97), const Offset(76, 95), ink);
      case _Mouth.wavy:
        final path = Path()..moveTo(58, 97);
        for (var i = 0; i < 4; i++) {
          path.relativeQuadraticBezierTo(2.9, i.isEven ? -5 : 5, 5.8, 0);
        }
        canvas.drawPath(path, ink);
      case _Mouth.frown:
        canvas.drawPath(
          Path()
            ..moveTo(60, 101)
            ..quadraticBezierTo(69, 91 + _wave(10), 79, 100.5),
          ink,
        );
      case _Mouth.teeth:
        final box = RRect.fromLTRBR(58, 92, 81, 103, const Radius.circular(4));
        canvas
          ..drawRRect(box, _fill(BoyColors.white))
          ..drawLine(
            const Offset(58, 97.5),
            const Offset(81, 97.5),
            _line(BoyColors.ink, 1.2),
          );
        for (final x in [64.0, 69.5, 75.0]) {
          canvas.drawLine(
            Offset(x, 92),
            Offset(x, 103),
            _line(BoyColors.ink, 1.2),
          );
        }
        canvas.drawRRect(box, ink);
      case _Mouth.yawn:
        final open = 0.6 + 0.4 * _wave(2).abs();
        final box = Rect.fromCenter(
          center: const Offset(70, 98),
          width: 10,
          height: 12 * open,
        );
        canvas
          ..drawOval(box, _fill(BoyColors.mouth))
          ..drawOval(box, ink);
    }
  }

  void _hair() {
    final hair = Path()
      ..moveTo(33, 81)
      ..quadraticBezierTo(24, 72, 16, 75)
      ..quadraticBezierTo(12.5, 68, 12, 62)
      ..quadraticBezierTo(8, 63, 8.4, 56)
      ..quadraticBezierTo(8.5, 43, 19.5, 35.5)
      ..quadraticBezierTo(11, 36, 12, 32)
      ..quadraticBezierTo(16, 27, 25.5, 29)
      ..quadraticBezierTo(24.5, 18, 31.5, 15.6)
      ..quadraticBezierTo(34, 16.5, 32.5, 24.5)
      ..quadraticBezierTo(46, 6, 70.5, 6)
      ..quadraticBezierTo(76, 8, 70.5, 13)
      ..quadraticBezierTo(85, 12.5, 97, 23)
      ..quadraticBezierTo(107, 23, 111, 26.5)
      ..quadraticBezierTo(111, 31.5, 105.5, 33)
      ..quadraticBezierTo(116, 42, 114.5, 53)
      ..quadraticBezierTo(112.5, 56.5, 109.5, 51)
      ..quadraticBezierTo(110.5, 64, 102, 73)
      ..quadraticBezierTo(101, 47, 83, 39)
      ..quadraticBezierTo(78, 51, 63.5, 51)
      ..quadraticBezierTo(66.5, 45, 65.5, 39)
      ..quadraticBezierTo(57, 51, 39, 51.5)
      ..quadraticBezierTo(33, 62, 33, 81)
      ..close();
    canvas
      ..drawPath(hair, _fill(BoyColors.hair))
      ..save()
      ..clipPath(hair)
      ..drawPath(
        Path()
          ..moveTo(18, 52)
          ..quadraticBezierTo(24, 34, 42, 26),
        _line(BoyColors.hairLight, 4),
      )
      ..drawPath(
        Path()
          ..moveTo(58, 16)
          ..quadraticBezierTo(80, 17, 95, 32),
        _line(BoyColors.hairLight, 4),
      )
      ..restore()
      ..drawPath(hair, _outline);
  }

  void _extras() {
    switch (face.extra) {
      case _Extra.none:
        return;
      case _Extra.sparks:
        final grow = 0.75 + 0.25 * _wave(8);
        for (final angle in [-0.95, -0.55, -0.15]) {
          final way = Offset(cos(angle), sin(angle));
          const centre = Offset(104, 40);
          canvas.drawLine(
            centre + way * 21,
            centre + way * (21 + 12 * grow),
            _line(BoyColors.spark, 4.4),
          );
        }
      case _Extra.heart:
        for (var i = 0; i < 2; i++) {
          final t = (time * 3 + i * 0.5) % 1;
          _heart(
            Offset(118 + 5 * sin(t * 2 * pi), 50 - 34 * t),
            6.5 - i * 1.5,
            sin(t * pi),
          );
        }
      case _Extra.thought:
        for (var i = 0; i < 3; i++) {
          final on = 0.45 + 0.55 * max(0, _wave(4, -i * 0.16));
          canvas
            ..drawCircle(
              Offset(112 + i * 9, 34 - i * 10),
              2.6 + i * 1.7,
              _fill(BoyColors.white.withValues(alpha: on)),
            )
            ..drawCircle(
              Offset(112 + i * 9, 34 - i * 10),
              2.6 + i * 1.7,
              _line(BoyColors.ink.withValues(alpha: on), 1.6),
            );
        }
      case _Extra.sleep:
        for (var i = 0; i < 3; i++) {
          final t = (time * 2 + i / 3) % 1;
          final at = Offset(108 + 18 * t, 46 - 34 * t);
          final half = 3 + 4 * t;
          canvas.drawPath(
            Path()
              ..moveTo(at.dx - half, at.dy - half)
              ..lineTo(at.dx + half, at.dy - half)
              ..lineTo(at.dx - half, at.dy + half)
              ..lineTo(at.dx + half, at.dy + half),
            _line(BoyColors.water.withValues(alpha: sin(t * pi)), 2.6),
          );
        }
      case _Extra.tear:
        final t = (time * 3) % 1;
        _drop(Offset(47, 88 + 22 * t * t), 4.2, 1 - t * t * t);
      case _Extra.sweat:
        for (var i = 0; i < 2; i++) {
          final t = (time * 4 + i * 0.5) % 1;
          _drop(
            Offset(i == 0 ? 112 : 119, 38 + i * 12 + 14 * t),
            4.6 - i,
            1 - t * t,
          );
        }
      case _Extra.steam:
        for (final (i, x) in [30.0, 98.0].indexed) {
          final t = (time * 6 + i * 0.4) % 1;
          final side = i == 0 ? -1 : 1;
          for (var n = 0; n < 3; n++) {
            canvas.drawCircle(
              Offset(x + side * (6 + 14 * t + n * 4), 12 - 16 * t + n * 5),
              4.0 + 3 * t - n,
              _fill(BoyColors.steam.withValues(alpha: 0.8 * (1 - t))),
            );
          }
        }
    }
  }

  void _drop(Offset at, double r, double opacity) {
    final path = Path()
      ..moveTo(at.dx, at.dy - r * 1.8)
      ..quadraticBezierTo(at.dx + r * 1.4, at.dy, at.dx, at.dy + r)
      ..quadraticBezierTo(at.dx - r * 1.4, at.dy, at.dx, at.dy - r * 1.8)
      ..close();
    canvas
      ..drawPath(path, _fill(BoyColors.water.withValues(alpha: opacity)))
      ..drawPath(path, _line(BoyColors.ink.withValues(alpha: opacity), 1.4));
  }

  void _heart(Offset at, double r, double opacity) {
    final path = Path()
      ..moveTo(at.dx, at.dy + r)
      ..cubicTo(
        at.dx - r * 2,
        at.dy - r * 0.4,
        at.dx - r * 0.8,
        at.dy - r * 1.6,
        at.dx,
        at.dy - r * 0.4,
      )
      ..cubicTo(
        at.dx + r * 0.8,
        at.dy - r * 1.6,
        at.dx + r * 2,
        at.dy - r * 0.4,
        at.dx,
        at.dy + r,
      )
      ..close();
    canvas.drawPath(path, _fill(BoyColors.heart.withValues(alpha: opacity)));
  }
}
