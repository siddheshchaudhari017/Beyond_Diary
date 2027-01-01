import 'dart:math';
import 'dart:ui' as ui;

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_pose.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:flutter/widgets.dart';

/// Everything is measured in this space. The feet stand at its lower edge.
const avatarSize = Size(200, 400);

/// Draws a whole character. Every part is a shape and not a picture, so any
/// combination fits together and stays sharp.
void paintAvatar(
  Canvas canvas,
  Avatar avatar, [
  AvatarPose pose = const AvatarPose(),
]) => _Figure(canvas, avatar, pose).paint();

Color _dark(Color color, double by) => Color.lerp(color, AvatarColors.ink, by)!;

Paint _soft(Color color, double alpha, double blur) => Paint()
  ..color = color.withValues(alpha: alpha)
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

Color _light(Color color, double by) =>
    Color.lerp(color, AvatarColors.light, by)!;

Paint _fill(Color color) => Paint()..color = color;
Paint _line(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// The same shape on the other side of the character.
Path _mirror(Path path) => path.transform(
  (Matrix4.identity()
        ..translateByDouble(200, 0, 0, 1)
        ..scaleByDouble(-1, 1, 1, 1))
      .storage,
);

Path _circles(Iterable<(double, double, double)> circles) => circles.fold(
  Path(),
  (path, circle) => Path.combine(
    PathOperation.union,
    path,
    Path()..addOval(
      Rect.fromCircle(center: Offset(circle.$1, circle.$2), radius: circle.$3),
    ),
  ),
);

class _Figure {
  _Figure(this.canvas, this.avatar, this.pose)
    : female = avatar[AvatarPart.body] == 'female',
      skin = AvatarColors.skin[avatar[AvatarPart.skin]] ?? _noColour,
      hair = AvatarColors.hair[avatar[AvatarPart.hairColour]] ?? _noColour,
      cloth = AvatarColors.cloth[avatar[AvatarPart.topColour]] ?? _noColour,
      legs = AvatarColors.cloth[avatar[AvatarPart.bottomColour]] ?? _noColour,
      shoe = AvatarColors.cloth[avatar[AvatarPart.shoesColour]] ?? _noColour;

  static const _noColour = AvatarColors.light;

  final Canvas canvas;
  final Avatar avatar;
  final AvatarPose pose;
  late final AvatarFace face = faceOf(pose.feeling);
  final bool female;
  final Color skin;
  final Color hair;
  final Color cloth;
  final Color legs;
  final Color shoe;

  String get _top => avatar[AvatarPart.top];
  String get _bottom => avatar[AvatarPart.bottom];
  String get _hair => avatar[AvatarPart.hair];
  String get _hat => avatar[AvatarPart.hat];

  /// Half the width at the shoulders, the waist and the hips.
  double get _shoulder => female ? 31 : 38;
  double get _waist => female ? 24 : 32;
  double get _hip => female ? 31 : 32;

  /// Hair in front throws its shadow on the face.
  bool _overFace = false;
  Path? _body;

  /// Round like clay: light falls from the upper left, the far side lies in
  /// its own shadow, and the edge is soft.
  void _shape(Path path, Color color, {double edge = 0.9}) {
    final box = path.getBounds();
    if (box.isEmpty) return;
    if (_overFace) {
      _inside(
        _skull,
        () => canvas.drawPath(
          path.shift(const Offset(1, 5)),
          _soft(AvatarColors.shade, 0.3, 3.5),
        ),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          [_light(color, 0.2), color, AvatarColors.shaded(color, 0.5)],
          const [0, 0.5, 1],
          TileMode.clamp,
          (Matrix4.identity()
                ..translateByDouble(
                  box.left + box.width * 0.34,
                  box.top + box.height * 0.26,
                  0,
                  1,
                )
                ..scaleByDouble(box.width * 0.86, box.height * 0.92, 1, 1))
              .storage,
        ),
    );
    if (box.shortestSide > 30) {
      Path around(Offset by) => Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(box.inflate(24))
        ..addPath(path, by);
      _inside(path, () {
        canvas
          ..drawPath(
            around(const Offset(-5, -6)),
            _soft(AvatarColors.shaded(color, 1), 0.6, 5),
          )
          ..drawPath(
            around(const Offset(2.5, 3)),
            _soft(_light(color, 0.6), 0.45, 2.5),
          );
      });
    }
    canvas.drawPath(
      path,
      _line(
        _dark(AvatarColors.shaded(color, 0.7), 0.3).withValues(alpha: 0.6),
        edge,
      ),
    );
  }

  void _inside(Path path, VoidCallback draw) {
    canvas
      ..save()
      ..clipPath(path);
    draw();
    canvas.restore();
  }

  void paint() {
    canvas
      ..save()
      ..translate(0, -pose.hop);
    final breath = pose.breath * 1.2;
    _head(behind: true, breath: breath);
    if (!pose.seated) _legs();
    canvas
      ..save()
      ..translate(0, breath);
    _neck();
    if (pose.seated) {
      // Long clothes end in the lap.
      canvas
        ..save()
        ..clipRect(const Rect.fromLTRB(-50, 0, 250, 240));
      _torso();
      canvas.restore();
      _crossedLegs();
    } else {
      _torso();
    }
    if (pose.prop == AvatarProp.microphone) {
      // The hand closes around the handle, in front of the chin.
      canvas.restore();
      _head(behind: false, breath: breath);
      canvas
        ..save()
        ..translate(0, breath);
      _microphone();
      _arms();
      canvas.restore();
    } else {
      // Near the chin, a hand lies over the face.
      final high =
          (pose.leftTo?.$2.dy ?? 200) < 140 ||
          (pose.rightTo?.$2.dy ?? 200) < 140;
      if (!high) {
        _hold();
        _arms();
      }
      canvas.restore();
      _head(behind: false, breath: breath);
      if (high) _arms();
    }
    _sign();
    canvas.restore();
  }

  // ------------------------------------------- Things in front and around

  void _hold() {
    switch (pose.prop) {
      case AvatarProp.book:
        for (final side in [-1.0, 1.0]) {
          Path half(double out, double top, double low, double dip) => Path()
            ..moveTo(100, top + dip)
            ..quadraticBezierTo(
              100 + side * out * 0.5,
              top - 7,
              100 + side * out,
              top,
            )
            ..lineTo(100 + side * (out - 3), low)
            ..quadraticBezierTo(100 + side * out * 0.5, low - 5, 100, low + dip)
            ..close();
          // The pages look out above the cover.
          _shape(half(39, 161, 205, 8), AvatarColors.paper);
          _shape(half(42, 166, 212, 8), AvatarColors.binding);
          canvas.drawPath(
            half(33, 175, 202, 5).shift(Offset(side * 4, 0)),
            _line(AvatarColors.gold, 1.6),
          );
        }
        canvas.drawLine(
          const Offset(100, 175),
          const Offset(100, 219),
          _line(_dark(AvatarColors.binding, 0.5), 2.4),
        );
      case AvatarProp.letter:
        final box = RRect.fromLTRBR(
          66,
          162,
          134,
          208,
          const Radius.circular(4),
        );
        _shape(Path()..addRRect(box), AvatarColors.paper);
        canvas.drawPath(
          Path()
            ..moveTo(68, 165)
            ..lineTo(100, 190)
            ..lineTo(132, 165),
          _line(_dark(AvatarColors.paper, 0.35), 2),
        );
        _heart(const Offset(100, 188), 7, AvatarColors.ruby);
      case AvatarProp.microphone || AvatarProp.none:
        break;
    }
  }

  void _microphone() {
    final hand = pose.rightTo?.$2 ?? const Offset(20, 150);
    final top = Offset(100 + hand.dx - 5, hand.dy - 21);
    canvas
      ..drawLine(
        top,
        Offset(100 + hand.dx + 2, hand.dy + 14),
        _line(AvatarColors.ink, 8),
      )
      ..drawLine(
        top,
        Offset(100 + hand.dx + 2, hand.dy + 14),
        _line(_light(AvatarColors.ink, 0.25), 4),
      );
    _shape(
      Path()..addOval(Rect.fromCircle(center: top, radius: 9)),
      AvatarColors.cloth['grey']!,
    );
    for (final y in const [-3.5, 0.0, 3.5]) {
      canvas.drawLine(
        top + Offset(-6.5, y),
        top + Offset(6.5, y),
        _line(_dark(AvatarColors.cloth['grey']!, 0.4), 1),
      );
    }
  }

  void _crossedLegs() {
    const covered = {'dress', 'gown', 'kurta', 'sherwani'};
    final lap = covered.contains(_top) ? cloth : legs;
    final bare =
        !covered.contains(_top) &&
        const {'shorts', 'skirt', 'pleated'}.contains(_bottom);
    canvas.drawRect(const Rect.fromLTRB(78, 228, 122, 258), _fill(lap));
    for (final side in [-1.0, 1.0]) {
      final thigh = Path()
        ..moveTo(100 + side * 4, 226)
        ..quadraticBezierTo(100 + side * 44, 214, 100 + side * 60, 240)
        ..quadraticBezierTo(100 + side * 62, 258, 100 + side * 40, 260)
        ..lineTo(100 + side * 2, 256)
        ..close();
      _shape(thigh, lap);
    }
    for (final side in [-1.0, 1.0]) {
      final shin = Path()
        ..moveTo(100 + side * 52, 244)
        ..quadraticBezierTo(100 + side * 20, 246, 100 - side * 12, 262);
      final colour = bare ? skin : lap;
      canvas
        ..drawPath(shin, _line(_dark(colour, 0.38), 19))
        ..drawPath(shin, _line(colour, 17));
      _shape(
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(100 - side * 24, 266),
              width: 32,
              height: 15,
            ),
            const Radius.circular(8),
          ),
        ),
        shoe,
      );
    }
  }

  double _wave(int times, [double shift = 0]) =>
      sin((pose.time * times + shift) * 2 * pi);

  /// Makes the feeling clear even when the face is small.
  void _sign() {
    final time = pose.time;
    switch (face.sign) {
      case AvatarSign.none:
        return;
      case AvatarSign.sparks:
        // The raised hand already has them.
        if (pose.cheer > 0) return;
        final grow = 0.75 + 0.25 * _wave(8);
        for (final angle in const [-0.95, -0.55, -0.15]) {
          final way = Offset(cos(angle), sin(angle));
          const centre = Offset(122, 54);
          canvas.drawLine(
            centre + way * 35,
            centre + way * (35 + 11 * grow),
            _line(AvatarColors.spark, 4.2),
          );
        }
      case AvatarSign.heart:
        for (var i = 0; i < 2; i++) {
          final t = (time * 3 + i * 0.5 + 0.3) % 1;
          _heart(
            Offset(150 + 5 * sin(t * 2 * pi), 60 - 34 * t),
            7.5 - i * 1.5,
            AvatarColors.heart.withValues(alpha: sin(t * pi)),
          );
        }
      case AvatarSign.thought:
        for (var i = 0; i < 3; i++) {
          final on = 0.45 + 0.55 * max(0, _wave(4, 0.2 - i * 0.16));
          final at = Offset(141 + i * 9, 40 - i * 11);
          canvas
            ..drawCircle(
              at,
              2.8 + i * 1.8,
              _fill(AvatarColors.light.withValues(alpha: on)),
            )
            ..drawCircle(
              at,
              2.8 + i * 1.8,
              _line(AvatarColors.ink.withValues(alpha: on), 1.5),
            );
        }
      case AvatarSign.sleep:
        for (var i = 0; i < 3; i++) {
          final t = (time * 2 + i / 3 + 0.15) % 1;
          final at = Offset(140 + 20 * t, 52 - 38 * t);
          final half = 3 + 4 * t;
          canvas.drawPath(
            Path()
              ..moveTo(at.dx - half, at.dy - half)
              ..lineTo(at.dx + half, at.dy - half)
              ..lineTo(at.dx - half, at.dy + half)
              ..lineTo(at.dx + half, at.dy + half),
            _line(AvatarColors.water.withValues(alpha: sin(t * pi)), 2.6),
          );
        }
      case AvatarSign.tear:
        final t = (time * 3 + 0.3) % 1;
        _drop(Offset(74, 95 + 22 * t * t), 4.4, 1 - t * t * t);
      case AvatarSign.sweat:
        for (var i = 0; i < 2; i++) {
          final t = (time * 4 + i * 0.5 + 0.2) % 1;
          _drop(Offset(144 + i * 8, 46 + i * 12 + 14 * t), 5.0 - i, 1 - t * t);
        }
      case AvatarSign.steam:
        for (final side in [-1, 1]) {
          final t = (time * 6 + side * 0.2 + 0.4) % 1;
          for (var n = 0; n < 3; n++) {
            canvas.drawCircle(
              Offset(100 + side * (40 + 14 * t + n * 4), 30 - 16 * t + n * 5),
              4.2 + 3 * t - n,
              _fill(AvatarColors.steam.withValues(alpha: 0.85 * (1 - t))),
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
      ..drawPath(path, _fill(AvatarColors.water.withValues(alpha: opacity)))
      ..drawPath(path, _line(AvatarColors.ink.withValues(alpha: opacity), 1.2));
  }

  // ---------------------------------------------------------------- Legs

  void _legs() {
    if (_top == 'gown') return _feet();
    final bare = const {'shorts', 'skirt', 'pleated'}.contains(_bottom);
    final covered = const {'dress'}.contains(_top);
    final wide = _bottom == 'cargo';
    final slim = const {'joggers', 'chinos'}.contains(_bottom);

    Path leg({required double ankle, double end = 376, double knee = 0}) =>
        Path()
          ..moveTo(100 - _hip, 222)
          ..quadraticBezierTo(100 - _hip - 2 - knee, 290, 82 - ankle, end)
          ..lineTo(82 + ankle, end)
          ..quadraticBezierTo(97, 290, 101, 244)
          ..lineTo(101, 222)
          ..close();

    if (bare || covered) {
      for (final side in [leg(ankle: 6), _mirror(leg(ankle: 6))]) {
        _shape(side, skin);
      }
      for (final x in [81.0, 119.0]) {
        canvas.drawArc(
          Rect.fromCenter(center: Offset(x, 306), width: 11, height: 7),
          0.1 * pi,
          0.8 * pi,
          false,
          _line(_dark(skin, 0.2), 1.3),
        );
      }
    }
    _feet();
    if (covered) return;
    switch (_bottom) {
      case 'shorts':
        final short = Path()
          ..moveTo(100 - _hip, 220)
          ..lineTo(100 - _hip - 5, 292)
          ..lineTo(98, 294)
          ..lineTo(101, 246)
          ..lineTo(101, 220)
          ..close();
        for (final side in [short, _mirror(short)]) {
          _shape(side, legs);
        }
        _stitch(const Offset(72, 284), const Offset(97, 286));
        _stitch(const Offset(103, 286), const Offset(128, 284));
      case 'skirt' || 'pleated':
        final skirt = Path()
          ..moveTo(100 - _hip + 2, 216)
          ..quadraticBezierTo(62, 250, 54, 288)
          ..quadraticBezierTo(100, 300, 146, 288)
          ..quadraticBezierTo(138, 250, 98 + _hip, 216)
          ..close();
        _shape(skirt, legs);
        _inside(skirt, () {
          if (_bottom == 'skirt') {
            canvas.drawPath(
              Path()
                ..moveTo(50, 280)
                ..quadraticBezierTo(100, 293, 150, 280),
              _line(_light(legs, 0.4), 3),
            );
            return;
          }
          for (var i = 0; i < 8; i++) {
            final x = 58.0 + i * 12;
            canvas.drawPath(
              Path()
                ..moveTo(100 + (x - 100) * 0.62, 214)
                ..lineTo(x, 300)
                ..lineTo(x + 5, 300)
                ..close(),
              _fill(_dark(legs, 0.22)),
            );
          }
          canvas
            ..drawLine(
              const Offset(50, 262),
              const Offset(150, 262),
              _line(_light(legs, 0.45), 2),
            )
            ..drawLine(
              const Offset(50, 268),
              const Offset(150, 268),
              _line(_light(legs, 0.45), 1),
            );
        });
      default:
        final ankle = wide ? 15.0 : (slim ? 9.5 : 12.5);
        final left = leg(
          ankle: ankle,
          end: slim ? 368 : 373,
          knee: wide ? 5 : 1,
        );
        for (final side in [left, _mirror(left)]) {
          _shape(side, legs);
        }
        _trousers(ankle);
    }
  }

  void _trousers(double ankle) {
    final seam = _line(_dark(legs, 0.3), 1.2);
    canvas.drawLine(const Offset(100, 228), const Offset(100, 250), seam);
    switch (_bottom) {
      case 'jeans':
        for (final s in [-1, 1]) {
          canvas
            ..drawPath(
              Path()
                ..moveTo(100 + s * 12, 228)
                ..quadraticBezierTo(
                  100 + s * 14,
                  243,
                  100 + s * (_hip + 1),
                  243,
                ),
              seam,
            )
            // Worn, lighter knees and turned-up ends.
            ..drawOval(
              Rect.fromCenter(
                center: Offset(100 + s * 19, 296),
                width: 15,
                height: 50,
              ),
              _fill(_light(legs, 0.3).withValues(alpha: 0.45)),
            )
            ..drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(
                  center: Offset(100 + s * 18, 369),
                  width: ankle * 2 + 3,
                  height: 9,
                ),
                const Radius.circular(3),
              ),
              _fill(_light(legs, 0.34)),
            );
        }
      case 'joggers':
        for (final s in [-1, 1]) {
          canvas
            ..drawPath(
              Path()
                ..moveTo(100 + s * (_hip - 2), 226)
                ..quadraticBezierTo(
                  100 + s * (_hip - 1),
                  290,
                  100 + s * 25.5,
                  360,
                ),
              _line(_light(legs, 0.75), 3),
            )
            ..drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(
                  center: Offset(100 + s * 18, 365),
                  width: ankle * 2 + 1,
                  height: 9,
                ),
                const Radius.circular(3.5),
              ),
              _fill(_dark(legs, 0.25)),
            );
        }
      case 'cargo':
        for (final s in [-1, 1]) {
          final pocket = RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(100 + s * 26, 296),
              width: 17,
              height: 24,
            ),
            const Radius.circular(3),
          );
          canvas
            ..drawRRect(pocket, _fill(_light(legs, 0.1)))
            ..drawRRect(pocket, seam)
            ..drawLine(
              Offset(100 + s * 18, 291),
              Offset(100 + s * 34, 291),
              seam,
            );
        }
      default:
        for (final s in [-1, 1]) {
          canvas.drawLine(
            Offset(100 + s * 19, 244),
            Offset(100 + s * 18, 360),
            _line(_light(legs, 0.3), 1.2),
          );
        }
    }
  }

  void _stitch(Offset from, Offset to) =>
      canvas.drawLine(from, to, _line(_light(legs, 0.4), 1.2));

  void _feet() {
    for (final s in [-1, 1]) {
      canvas
        ..save()
        ..translate(100.0 + s * 19, 0)
        ..scale(s.toDouble(), 1);
      _foot(avatar[AvatarPart.shoes]);
      canvas.restore();
    }
  }

  /// A right foot seen from the front, turned a little outwards.
  void _foot(String kind) {
    final sole = Path()
      ..addRRect(
        RRect.fromLTRBR(-14, 389, 21, 396, const Radius.circular(3.5)),
      );
    final upper = Path()
      ..moveTo(-11, 372)
      ..quadraticBezierTo(-15, 384, -13, 392)
      ..lineTo(20, 392)
      ..quadraticBezierTo(21, 379, 10, 372)
      ..close();
    switch (kind) {
      case 'sandals':
        _shape(
          Path()
            ..moveTo(-8, 370)
            ..quadraticBezierTo(-12, 384, -11, 391)
            ..lineTo(18, 391)
            ..quadraticBezierTo(18, 381, 7, 370)
            ..close(),
          skin,
        );
        for (final y in [379.0, 387.0]) {
          canvas.drawLine(Offset(-11, y + 1), Offset(16, y), _line(shoe, 4.4));
        }
        _shape(sole, _dark(shoe, 0.35));
      case 'boots':
        _shape(
          Path()
            ..moveTo(-12, 346)
            ..lineTo(-13, 392)
            ..lineTo(20, 392)
            ..quadraticBezierTo(21, 379, 11, 374)
            ..lineTo(11, 346)
            ..close(),
          shoe,
        );
        canvas.drawLine(
          const Offset(-12, 351),
          const Offset(11, 351),
          _line(_light(shoe, 0.3), 3),
        );
        for (final y in [360.0, 367.0, 374.0]) {
          canvas.drawLine(
            Offset(-4, y),
            Offset(5, y + 2),
            _line(_light(shoe, 0.55), 1.5),
          );
        }
        _shape(sole, _dark(shoe, 0.5));
      case 'loafers':
        _shape(upper, shoe);
        canvas
          ..drawPath(
            Path()
              ..moveTo(-10, 383)
              ..quadraticBezierTo(3, 377, 15, 383),
            _line(_dark(shoe, 0.35), 2),
          )
          ..drawLine(
            const Offset(-1, 381),
            const Offset(6, 381),
            _line(AvatarColors.gold, 2.4),
          );
        _shape(sole, _dark(shoe, 0.55));
      case 'high_tops':
        _shape(
          Path()
            ..moveTo(-12, 354)
            ..lineTo(-14, 392)
            ..lineTo(21, 392)
            ..quadraticBezierTo(22, 378, 11, 373)
            ..lineTo(11, 352)
            ..close(),
          shoe,
        );
        canvas
          ..drawCircle(const Offset(6, 364), 4.2, _fill(AvatarColors.gold))
          ..drawOval(
            const Rect.fromLTRB(4, 381, 21, 393),
            _fill(AvatarColors.light),
          );
        for (final y in [368.0, 374.0, 380.0]) {
          canvas.drawLine(
            Offset(-9, y),
            Offset(1, y + 1),
            _line(AvatarColors.light, 1.8),
          );
        }
        _shape(sole, AvatarColors.gold);
      default:
        _shape(upper, shoe);
        canvas.drawPath(
          Path()
            ..moveTo(8, 384)
            ..quadraticBezierTo(14, 380, 20, 388),
          _line(_dark(shoe, 0.2), 1.6),
        );
        for (final y in [376.0, 380.0, 384.0]) {
          canvas.drawLine(
            Offset(-6, y),
            Offset(4, y + 0.6),
            _line(_dark(shoe, 0.45), 1.3),
          );
        }
        _shape(sole, AvatarColors.light);
    }
  }

  // --------------------------------------------------------------- Torso

  void _neck() {
    final neck = Path()
      ..addRRect(
        RRect.fromLTRBR(
          female ? 90.5 : 88,
          106,
          female ? 109.5 : 112,
          146,
          const Radius.circular(8),
        ),
      );
    canvas
      ..drawPath(neck, _fill(skin))
      // The chin throws a shadow.
      ..drawPath(neck, _fill(AvatarColors.shaded(skin, 0.3)));
    _inside(
      neck,
      () => canvas.drawOval(
        const Rect.fromLTRB(80, 100, 120, 133),
        _soft(AvatarColors.shaded(skin, 1), 0.75, 3),
      ),
    );
  }

  Path _trunk({double hem = 232, double flare = 0, bool open = false}) {
    final neck = open ? 15.0 : 12.5;
    return Path()
      ..moveTo(100 - neck, 131)
      ..quadraticBezierTo(100 - _shoulder * 0.7, 134, 100 - _shoulder, 141)
      ..quadraticBezierTo(100 - _shoulder - 4, 150, 100 - _shoulder + 1, 170)
      ..quadraticBezierTo(100 - _waist, 188, 100 - _waist, 198)
      ..quadraticBezierTo(
        100 - _hip - 1 - flare * 0.35,
        216,
        100 - _hip - 1 - flare,
        hem,
      )
      ..quadraticBezierTo(100, hem + 4 + flare * 0.3, 101 + _hip + flare, hem)
      ..quadraticBezierTo(101 + _hip + flare * 0.35, 216, 100 + _waist, 198)
      ..quadraticBezierTo(100 + _waist, 188, 99 + _shoulder, 170)
      ..quadraticBezierTo(104 + _shoulder, 150, 100 + _shoulder, 141)
      ..quadraticBezierTo(100 + _shoulder * 0.7, 134, 100 + neck, 131)
      ..quadraticBezierTo(100, open ? 158 : 145, 100 - neck, 131)
      ..close();
  }

  void _torso() {
    final shape = switch (_top) {
      'kurta' => _trunk(hem: 290, flare: 7),
      'sherwani' => _trunk(hem: 300, flare: 6),
      'dress' => _trunk(hem: 296, flare: 24, open: true),
      'gown' => _trunk(hem: 388, flare: 34, open: true),
      'sequin_top' => _trunk(hem: 226, open: true),
      _ => _trunk(),
    };
    final edge = _line(_dark(cloth, 0.32), 1.3);
    final pale = _light(cloth, 0.62);
    _body = shape;
    _shape(shape, cloth);
    _inside(shape, () {
      switch (_top) {
        case 'striped_tee':
          for (var y = 150.0; y < 236; y += 15) {
            canvas.drawPath(
              Path()
                ..moveTo(50, y)
                ..quadraticBezierTo(100, y + 6, 150, y),
              _line(pale, 6),
            );
          }
        case 'sweater':
          for (final y in [168.0, 176.0]) {
            final zigzag = Path()..moveTo(56, y);
            for (var x = 62.0; x < 150; x += 6) {
              zigzag.lineTo(x, y + (((x - 62) ~/ 6).isEven ? -5 : 0));
            }
            canvas.drawPath(zigzag, _line(pale, 2.2));
          }
          canvas.drawRect(
            const Rect.fromLTRB(40, 222, 160, 240),
            _fill(_dark(cloth, 0.16)),
          );
          for (var x = 62.0; x < 140; x += 5) {
            canvas.drawLine(Offset(x, 223), Offset(x, 236), edge);
          }
        case 'hoodie':
          final pocket = Path()
            ..moveTo(80, 198)
            ..lineTo(120, 198)
            ..lineTo(128, 222)
            ..lineTo(72, 222)
            ..close();
          canvas
            ..drawPath(pocket, _fill(_dark(cloth, 0.08)))
            ..drawPath(pocket, edge)
            ..drawRect(
              const Rect.fromLTRB(40, 226, 160, 240),
              _fill(_dark(cloth, 0.18)),
            );
        case 'denim_jacket':
          _openFront(AvatarColors.light, width: 15);
          for (final s in [-1, 1]) {
            final x = 100.0 + s * 25;
            final pocket = Rect.fromCenter(
              center: Offset(x, 170),
              width: 15,
              height: 15,
            );
            canvas
              ..drawRect(pocket, edge)
              ..drawLine(pocket.topLeft, pocket.topRight, _line(pale, 2))
              ..drawCircle(Offset(x, 166), 1.5, _fill(AvatarColors.gold));
          }
        case 'varsity_jacket':
          _openFront(AvatarColors.light, width: 9);
          canvas.drawRect(
            const Rect.fromLTRB(40, 221, 160, 240),
            _fill(AvatarColors.cloth['cream']!),
          );
          for (final y in [225.0, 230.0]) {
            canvas.drawLine(
              Offset(40, y),
              Offset(160, y),
              _line(_dark(cloth, 0.1), 2),
            );
          }
          _star(const Offset(123, 168), 9, AvatarColors.gold);
        case 'blazer':
          _openFront(AvatarColors.light, width: 17, end: 196);
          canvas
            ..drawPath(
              Path()
                ..moveTo(100, 145)
                ..lineTo(104.5, 152)
                ..lineTo(106, 190)
                ..lineTo(100, 199)
                ..lineTo(94, 190)
                ..lineTo(95.5, 152)
                ..close(),
              _fill(AvatarColors.ruby),
            )
            ..drawCircle(const Offset(100, 207), 2, _fill(AvatarColors.gold));
          for (final s in [-1, 1]) {
            final lapel = Path()
              ..moveTo(100 + s * 12, 131)
              ..lineTo(100 + s * 28, 154)
              ..lineTo(100 + s * 21, 159)
              ..lineTo(100 + s * 25, 164)
              ..lineTo(100, 200)
              ..close();
            canvas
              ..drawPath(lapel, _fill(_dark(cloth, 0.12)))
              ..drawPath(lapel, edge);
          }
        case 'sequin_top' || 'gown':
          final random = Random(4);
          for (var i = 0; i < (_top == 'gown' ? 150 : 110); i++) {
            canvas.drawCircle(
              Offset(
                50 + random.nextDouble() * 100,
                146 + random.nextDouble() * (_top == 'gown' ? 244 : 84),
              ),
              0.8 + random.nextDouble() * 1.3,
              _fill(
                _light(
                  cloth,
                  0.75,
                ).withValues(alpha: 0.35 + random.nextDouble() * 0.65),
              ),
            );
          }
          if (_top == 'gown') {
            for (final x in [70.0, 100.0, 132.0]) {
              canvas.drawPath(
                Path()
                  ..moveTo(100 + (x - 100) * 0.4, 206)
                  ..quadraticBezierTo(x, 290, x, 392),
                edge,
              );
            }
          }
        case 'dress':
          for (final x in [66.0, 86.0, 114.0, 134.0]) {
            canvas.drawPath(
              Path()
                ..moveTo(100 + (x - 100) * 0.6, 202)
                ..quadraticBezierTo(x, 250, x + (x - 100) * 0.2, 300),
              edge,
            );
          }
          canvas.drawPath(
            Path()
              ..moveTo(60, 199)
              ..quadraticBezierTo(100, 205, 140, 199),
            _line(pale, 5),
          );
        case 'kurta' || 'sherwani':
          final trim = _top == 'kurta' ? pale : AvatarColors.gold;
          canvas
            ..drawLine(
              const Offset(100, 140),
              Offset(100, _top == 'kurta' ? 196 : 306),
              _line(trim, _top == 'kurta' ? 7 : 5),
            )
            ..drawPath(
              Path()
                ..moveTo(40, _top == 'kurta' ? 284 : 292)
                ..quadraticBezierTo(
                  100,
                  _top == 'kurta' ? 289 : 297,
                  160,
                  _top == 'kurta' ? 284 : 292,
                ),
              _line(trim, 3.4),
            );
          for (var y = 152.0; y < (_top == 'kurta' ? 196 : 250); y += 12) {
            canvas.drawCircle(
              Offset(100, y),
              1.8,
              _fill(_dark(cloth, _top == 'kurta' ? 0.35 : 0.5)),
            );
          }
          if (_top == 'sherwani') {
            for (final s in [-1, 1]) {
              for (var i = 0; i < 4; i++) {
                _star(
                  Offset(100.0 + s * (13 + i * 2), 158.0 + i * 16),
                  3.6,
                  AvatarColors.gold,
                );
              }
            }
          }
        case 'shirt':
          canvas.drawLine(const Offset(100, 144), const Offset(100, 236), edge);
          for (var y = 156.0; y < 232; y += 15) {
            canvas.drawCircle(Offset(103, y), 1.6, _fill(_dark(cloth, 0.45)));
          }
          final pocket = Path()
            ..moveTo(112, 164)
            ..lineTo(126, 164)
            ..lineTo(126, 176)
            ..lineTo(119, 180)
            ..lineTo(112, 176)
            ..close();
          canvas.drawPath(pocket, edge);
        case 'polo':
          canvas.drawRect(
            const Rect.fromLTRB(96, 140, 104, 166),
            _fill(_dark(cloth, 0.14)),
          );
          for (final y in [150.0, 159.0]) {
            canvas.drawCircle(Offset(100, y), 1.5, _fill(AvatarColors.light));
          }
        default:
          // A plain shirt with a small heart.
          _heart(const Offset(112, 166), 4.6, pale);
      }
    });
    // The head throws its shadow on the chest.
    _inside(
      shape,
      () => canvas.drawOval(
        const Rect.fromLTRB(66, 118, 138, 148),
        _soft(AvatarColors.shade, 0.3, 5),
      ),
    );
    _collar(edge);
  }

  /// What is worn under an open jacket.
  void _openFront(Color under, {required double width, double end = 240}) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(100 - width * 0.8, 128)
          ..lineTo(100 + width * 0.8, 128)
          ..lineTo(100 + (end < 240 ? 0 : width), end)
          ..lineTo(100 - (end < 240 ? 0 : width), end)
          ..close(),
        _fill(under),
      )
      ..drawLine(
        Offset(100 - width * 0.8, 130),
        Offset(100 - (end < 240 ? 0 : width), end),
        _line(_dark(cloth, 0.34), 1.6),
      )
      ..drawLine(
        Offset(100 + width * 0.8, 130),
        Offset(100 + (end < 240 ? 0 : width), end),
        _line(_dark(cloth, 0.34), 1.6),
      );
  }

  void _collar(Paint edge) {
    switch (_top) {
      case 'polo' || 'shirt' || 'denim_jacket':
        for (final s in [-1, 1]) {
          final flap = Path()
            ..moveTo(100 + s * 11, 127)
            ..lineTo(100 + s * 23, 136)
            ..lineTo(100 + s * 14, 151)
            ..lineTo(100 + s * 1, 142)
            ..close();
          _shape(flap, _light(cloth, 0.12));
        }
      case 'hoodie':
        final hood = Path()
          ..moveTo(84, 123)
          ..quadraticBezierTo(68, 128, 70, 139)
          ..quadraticBezierTo(82, 156, 100, 157)
          ..quadraticBezierTo(118, 156, 130, 139)
          ..quadraticBezierTo(132, 128, 116, 123)
          ..quadraticBezierTo(115, 139, 100, 142)
          ..quadraticBezierTo(85, 139, 84, 123)
          ..close();
        _shape(hood, _light(cloth, 0.08));
        for (final s in [-1, 1]) {
          canvas.drawLine(
            Offset(100 + s * 8, 154),
            Offset(100 + s * 9, 174),
            _line(AvatarColors.light, 1.8),
          );
        }
      case 'kurta' || 'sherwani':
        final band = Path()
          ..addRRect(
            RRect.fromLTRBR(86, 125, 114, 140, const Radius.circular(5)),
          );
        _shape(band, _top == 'kurta' ? cloth : AvatarColors.gold);
      case 'dress' || 'gown' || 'sequin_top':
        // A small necklace.
        canvas
          ..drawPath(
            Path()
              ..moveTo(87, 130)
              ..quadraticBezierTo(100, 149, 113, 130),
            _line(AvatarColors.gold, 1.3),
          )
          ..drawCircle(const Offset(100, 141), 2.4, _fill(AvatarColors.ruby));
      case 'blazer':
        for (final s in [-1, 1]) {
          canvas.drawPath(
            Path()
              ..moveTo(100 + s * 12, 126)
              ..lineTo(100 + s * 17, 135)
              ..lineTo(100 + s * 5, 147)
              ..lineTo(100, 141)
              ..close(),
            _fill(AvatarColors.light),
          );
        }
      default:
        canvas.drawPath(
          Path()
            ..moveTo(87, 131)
            ..quadraticBezierTo(100, 145, 113, 131),
          _line(
            _top == 'varsity_jacket'
                ? AvatarColors.cloth['cream']!
                : _dark(cloth, 0.16),
            4.4,
          ),
        );
    }
  }

  // ---------------------------------------------------------------- Arms

  void _arms() {
    _arm(-1, pose.left, pose.leftTo, pose.leftHand);
    _arm(1, pose.right, pose.rightTo, pose.rightHand);
  }

  void _arm(
    int side,
    (double, double) joint,
    (Offset, Offset)? to,
    AvatarHand shape,
  ) {
    final (shoulder, elbow) = joint;
    Offset way(double angle) => Offset(side * sin(angle), cos(angle));
    final from = Offset(100 + side * (_shoulder - 4), 149);
    var bend = from + way(shoulder) * 43;
    var hand = bend + way(shoulder + elbow) * 44;
    if (to != null) {
      Offset at(Offset place) => Offset(100 + side * place.dx, place.dy);
      // Narrow shoulders keep the elbow closer to the body.
      final near = Offset(to.$1.dx - 38 + _shoulder, to.$1.dy);
      bend = Offset.lerp(bend, at(near), pose.hold)!;
      hand = Offset.lerp(hand, at(to.$2), pose.hold)!;
    }
    final along = (hand - bend) / max((hand - bend).distance, 1);
    final wrist = hand - along * 6;
    final thick = female ? 13.0 : 16.0;

    Path limb(Offset a, Offset b, [Offset? c]) {
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);
      if (c != null) path.lineTo(c.dx, c.dy);
      return path;
    }

    void tube(Path path, Color color, double width, {bool flat = false}) {
      final cap = flat ? StrokeCap.butt : StrokeCap.round;
      // A straight end must stay in line.
      final aside = flat ? Offset.zero : Offset(-width, -width * 0.64);
      canvas
        ..drawPath(
          path,
          _line(_dark(AvatarColors.shaded(color, 0.7), 0.22), width + 1.4)
            ..strokeCap = cap,
        )
        ..drawPath(
          path,
          _line(AvatarColors.shaded(color, 0.55), width)..strokeCap = cap,
        )
        ..drawPath(
          path.shift(aside * 0.1),
          _line(color, width * 0.62)
            ..strokeCap = cap
            ..maskFilter = flat
                ? null
                : MaskFilter.blur(BlurStyle.normal, width * 0.1),
        )
        ..drawPath(
          path.shift(aside * 0.18),
          _line(_light(color, 0.3), width * 0.2)
            ..strokeCap = cap
            ..maskFilter = flat
                ? null
                : MaskFilter.blur(BlurStyle.normal, width * 0.1),
        );
    }

    if (_body case final body? when !pose.seated) {
      // An arm in front of the body darkens it a little.
      _inside(
        body,
        () => canvas.drawPath(
          limb(from, bend, hand).shift(const Offset(2, 5)),
          _soft(AvatarColors.shade, 0.3, 4)
            ..style = PaintingStyle.stroke
            ..strokeWidth = thick + 4
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        ),
      );
    }

    void fist() {
      // Across the arm, towards the side of the thumb.
      final inner = Offset(along.dy, -along.dx) * side.toDouble();
      final tips = switch (shape) {
        AvatarHand.fist => const <Offset>[],
        AvatarHand.open => [
          for (final (i, spread) in const [-0.62, -0.2, 0.2, 0.6].indexed)
            hand +
                along * (i == 0 || i == 3 ? 13 : 15) * cos(spread) +
                inner * 15 * sin(spread),
        ],
        AvatarHand.point => [hand + along * 17 - inner * 2],
      };
      final thumb =
          hand +
          (shape == AvatarHand.open
              ? inner * 11 + along * 4
              : Offset(-side * 5.5, -3));
      for (final (colour, grow) in [(_dark(skin, 0.38), 1.0), (skin, 0.0)]) {
        for (final tip in tips) {
          canvas.drawLine(hand, tip, _line(colour, 5 + 2 * grow));
        }
        if (shape == AvatarHand.open) {
          canvas.drawLine(hand, thumb, _line(colour, 5.4 + 2 * grow));
        } else {
          canvas.drawCircle(thumb, 3.8 + grow, _fill(colour));
        }
        canvas.drawCircle(hand, 8 + grow, _fill(colour));
      }
      canvas
        ..drawCircle(
          hand + const Offset(2.5, 3),
          4.5,
          _soft(AvatarColors.shaded(skin, 1), 0.35, 2),
        )
        ..drawCircle(
          hand - const Offset(2.5, 3),
          3,
          _soft(_light(skin, 0.6), 0.6, 1.6),
        );
      if (shape != AvatarHand.open) {
        // The fold where the thumb lies over the fingers.
        canvas.drawLine(
          hand + Offset(-side * 2.0, -1),
          hand + Offset(-side * 1.0, 3.5),
          _line(_dark(skin, 0.3), 1.2),
        );
      }
      if (side == 1 && pose.cheer > 0) {
        for (final angle in const [-2.0, -1.45, -0.9]) {
          final ray = Offset(cos(angle), sin(angle));
          final start = hand + Offset(6, -2) + ray * 17;
          canvas.drawLine(
            start,
            start + ray * (4 + 8 * pose.cheer),
            _line(AvatarColors.spark, 4),
          );
        }
      }
    }

    final sleeveless = const {'gown', 'sequin_top'}.contains(_top);
    final short = const {'tee', 'striped_tee', 'polo', 'dress'}.contains(_top);
    final sleeve = _top == 'varsity_jacket'
        ? AvatarColors.cloth['cream']!
        : cloth;
    if (sleeveless || short) {
      tube(limb(from, bend, wrist), skin, thick - 2);
      fist();
      if (sleeveless) return;
      // Starts round at the shoulder and ends in a straight edge.
      final edge = Offset.lerp(from, bend, 0.72)!;
      final down = (bend - from) / max((bend - from).distance, 1);
      final across = Offset(-down.dy, down.dx) * 40;
      _inside(
        Path()..addPolygon([
          edge + across,
          edge - across,
          edge - across - down * 80,
          edge + across - down * 80,
        ], true),
        () => tube(limb(from, bend), cloth, thick + 4),
      );
      if (_top == 'striped_tee' || _top == 'polo') {
        canvas.drawPath(
          limb(Offset.lerp(from, bend, 0.6)!, edge),
          _line(_light(cloth, 0.62), thick + 4)..strokeCap = StrokeCap.butt,
        );
      }
      return;
    }
    // A hand that does something is held in front of the sleeve.
    final busy = to != null || shape != AvatarHand.fist || shoulder > 1;
    if (!busy) fist();
    final end = busy ? wrist - along * 7 : wrist;
    tube(limb(from, bend, end), sleeve, thick + 3);
    if (const {
      'hoodie',
      'sweater',
      'varsity_jacket',
      'kurta',
      'sherwani',
      'shirt',
    }.contains(_top)) {
      final cuff = switch (_top) {
        'sherwani' => AvatarColors.gold,
        'kurta' || 'shirt' => _light(cloth, 0.5),
        'varsity_jacket' => cloth,
        _ => _dark(cloth, 0.2),
      };
      tube(
        busy
            ? limb(end - along * 2, end + along * 5)
            : limb(
                Offset.lerp(bend, wrist, 0.86)!,
                wrist + (hand - wrist) * 0.3,
              ),
        cuff,
        thick + 3.4,
        flat: true,
      );
    }
    if (busy) fist();
  }

  // ---------------------------------------------------------------- Head

  void _head({required bool behind, required double breath}) {
    canvas
      ..save()
      ..translate(100, 120 + breath)
      ..rotate(pose.tilt)
      ..translate(-100, -120);
    final covered = const {'cap', 'beanie'}.contains(_hat);
    if (behind) {
      if (covered) canvas.clipRect(const Rect.fromLTRB(-50, 52, 250, 420));
      _hairBehind();
    } else {
      _face();
      canvas.save();
      if (covered) canvas.clipRect(const Rect.fromLTRB(-50, 52, 250, 420));
      _overFace = true;
      _hairInFront();
      _overFace = false;
      canvas.restore();
      _glasses();
      _hatOn();
    }
    canvas.restore();
  }

  static final _skull = Path()
    ..moveTo(61, 76)
    ..cubicTo(61, 20, 139, 20, 139, 76)
    ..cubicTo(139, 102, 124, 124, 100, 124)
    ..cubicTo(76, 124, 61, 102, 61, 76)
    ..close();

  void _face() {
    for (final x in [60.0, 140.0]) {
      _shape(
        Path()..addOval(
          Rect.fromCenter(center: Offset(x, 84), width: 14, height: 19),
        ),
        skin,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(x, 84), width: 6, height: 10),
        x < 100 ? 0.6 * pi : 1.6 * pi,
        pi,
        false,
        _line(_dark(skin, 0.24), 1.3),
      );
    }
    _shape(_skull, skin);
    if (female) {
      for (final x in [60.0, 140.0]) {
        canvas.drawCircle(Offset(x, 95), 2.2, _fill(AvatarColors.gold));
      }
    }
    _beard();
    for (final x in [74.0, 126.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 98), width: 17, height: 10),
        Paint()
          ..color = pose.feeling == Feeling.angry
              ? AvatarColors.flush.withValues(alpha: 0.5)
              : AvatarColors.cheek.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      );
    }
    _eye(-1);
    _eye(1);
    _brow(-1);
    _brow(1);
    canvas
      ..drawPath(
        Path()
          ..moveTo(95.5, 96)
          ..quadraticBezierTo(100, 101.5, 104.5, 96),
        _line(_dark(skin, 0.3), 2),
      )
      ..drawOval(
        const Rect.fromLTRB(97.5, 89, 101.5, 95),
        _fill(_light(skin, 0.35).withValues(alpha: 0.7)),
      );
    _mouth();
  }

  void _eye(int side) {
    final centre = Offset(100.0 + side * 17, 81);
    final own = avatar[AvatarPart.eyes];
    final kind = switch (face.eyes) {
      AvatarEyes.smiling => 'smiling',
      AvatarEyes.half => 'sleepy',
      // Eyes that always smile have to open for a serious feeling.
      AvatarEyes.wide => own == 'bright' ? own : 'round',
      AvatarEyes.own when own == 'smiling' && face.worry != 0 => 'round',
      _ => own,
    };
    final closed = pose.blink > 0.7 || face.eyes == AvatarEyes.resting;
    final grown = face.eyes == AvatarEyes.wide ? 1.13 : 1.0;
    final ink = _line(AvatarColors.ink, 2.3);
    if (kind == 'smiling' || closed) {
      canvas.drawArc(
        Rect.fromCenter(
          center: centre + Offset(0, kind == 'smiling' ? 3 : -1),
          width: 15,
          height: kind == 'smiling' ? 12 : 8,
        ),
        kind == 'smiling' ? 1.08 * pi : 0.08 * pi,
        0.84 * pi,
        false,
        ink..strokeWidth = 2.6,
      );
      if (female) _lashes(centre, side, 0);
      return;
    }
    final (wide, high) = switch (kind) {
      'almond' => (19.0, 13.5),
      'bright' => (18.5, 21.0),
      'sleepy' => (17.5, 17.0),
      _ => (17.0, 18.5),
    };
    final box = Rect.fromCenter(
      center: centre,
      width: wide * grown,
      height: high * grown,
    );
    final white = kind == 'almond'
        ? (Path()
            ..moveTo(box.left, centre.dy + 1.5)
            ..quadraticBezierTo(
              centre.dx,
              box.top - 6,
              box.right,
              centre.dy - 1,
            )
            ..quadraticBezierTo(
              centre.dx,
              box.bottom + 5,
              box.left,
              centre.dy + 1.5,
            )
            ..close())
        : (Path()..addOval(box));
    canvas.drawPath(white, _fill(AvatarColors.light));
    _inside(white, () {
      // The lid lies in front of the eye.
      canvas.drawLine(
        box.topLeft,
        box.topRight,
        _soft(AvatarColors.shade, 0.35, 2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6,
      );
      final look = pose.look + face.look;
      final iris =
          centre + Offset(look.dx.clamp(-1, 1) * 3.4, look.dy.clamp(-1, 1) * 3);
      final colour =
          AvatarColors.eyes[avatar[AvatarPart.eyeColour]] ?? AvatarColors.ink;
      final r = kind == 'bright' ? 7.0 : 6.0;
      canvas
        ..drawCircle(iris, r, _fill(_dark(colour, 0.25)))
        ..drawCircle(iris + const Offset(0, 1), r - 1.2, _fill(colour))
        ..drawCircle(iris, r * 0.5, _fill(AvatarColors.ink))
        ..drawCircle(
          iris + const Offset(-1.8, -2.4),
          kind == 'bright' ? 2.4 : 1.8,
          _fill(AvatarColors.light),
        );
      if (kind == 'bright') {
        canvas.drawCircle(
          iris + const Offset(2.4, 2.4),
          1.2,
          _fill(AvatarColors.light),
        );
      }
      if (kind == 'sleepy') {
        final lid = Rect.fromLTRB(box.left, box.top, box.right, centre.dy - 2);
        canvas
          ..drawRect(lid, _fill(_dark(skin, 0.1)))
          ..drawLine(lid.bottomLeft, lid.bottomRight, ink);
      }
    });
    if (kind == 'almond') {
      canvas.drawPath(
        Path()
          ..moveTo(box.left, centre.dy + 1.5)
          ..quadraticBezierTo(centre.dx, box.top - 6, box.right, centre.dy - 1),
        ink,
      );
    } else if (kind != 'sleepy') {
      canvas.drawArc(box, 1.08 * pi, 0.84 * pi, false, ink);
    }
    if (female) _lashes(centre, side, high / 2);
  }

  void _lashes(Offset centre, int side, double high) {
    final corner = centre + Offset(side * 7.5, -high * 0.5);
    for (final (x, y) in const [(4.6, -3.4), (5.2, -0.4)]) {
      canvas.drawLine(
        corner,
        corner + Offset(side * x, y),
        _line(AvatarColors.ink, 1.8),
      );
    }
  }

  void _brow(int side) {
    final kind = avatar[AvatarPart.brows];
    final x = 100.0 + side * 17;
    final y = (pose.laugh ? 61.0 : 64.0) - face.browLift;
    final (inner, peak, outer) = switch (kind) {
      'arched' => (1.0, -6.0, 2.0),
      'straight' => (0.0, 0.0, 0.0),
      _ => (1.0, -4.0, 2.0),
    };
    canvas.drawPath(
      Path()
        ..moveTo(x - side * 9, y + inner - face.worry)
        ..quadraticBezierTo(
          x + side * 2,
          y + peak - face.worry * 0.3,
          x + side * 10,
          y + outer + face.worry * 0.5,
        ),
      _line(
        _dark(hair, 0.25),
        kind == 'thick' ? 4.6 : (kind == 'straight' ? 3.6 : 2.8),
      ),
    );
  }

  void _mouth() {
    final kind = pose.laugh
        ? 'laugh'
        : switch (face.mouth) {
            AvatarMouth.own => avatar[AvatarPart.mouth],
            AvatarMouth.laugh => 'laugh',
            AvatarMouth.smile => 'smile',
            AvatarMouth.soft => 'calm',
            final other => other.name,
          };
    final lip = _line(
      female ? AvatarColors.lip : _dark(skin, 0.55),
      female ? 2.8 : 2.3,
    );
    if (pose.talk > 0) {
      final open = Rect.fromCenter(
        center: const Offset(100, 109),
        width: 15 - 3 * pose.talk,
        height: 3 + 11 * pose.talk,
      );
      final hole = Path()..addOval(open);
      canvas.drawPath(hole, _fill(AvatarColors.mouth));
      _inside(
        hole,
        () => canvas.drawOval(
          Rect.fromCenter(center: open.bottomCenter, width: 12, height: 8),
          _fill(AvatarColors.tongue),
        ),
      );
      canvas.drawPath(hole, lip..strokeWidth = 1.8);
      return;
    }
    switch (kind) {
      case 'flat':
        canvas.drawLine(const Offset(93, 110), const Offset(108, 108), lip);
      case 'wavy':
        final path = Path()..moveTo(88, 110);
        for (var i = 0; i < 4; i++) {
          path.relativeQuadraticBezierTo(3, i.isEven ? -5 : 5, 6, 0);
        }
        canvas.drawPath(path, lip);
      case 'frown':
        canvas.drawPath(
          _curve(
            const Offset(90, 113),
            Offset(100, 102.5 + sin(pose.time * 20 * pi)),
            const Offset(110, 113),
          ),
          lip,
        );
      case 'teeth':
        final box = RRect.fromLTRBR(
          88,
          103.5,
          112,
          114.5,
          const Radius.circular(4),
        );
        canvas.drawRRect(box, _fill(AvatarColors.light));
        final gap = _line(AvatarColors.ink, 1.1);
        canvas.drawLine(const Offset(88, 109), const Offset(112, 109), gap);
        for (final x in const [94.0, 100.0, 106.0]) {
          canvas.drawLine(Offset(x, 103.5), Offset(x, 114.5), gap);
        }
        canvas.drawRRect(box, lip..strokeWidth = 2);
      case 'yawn':
        final box = Rect.fromCenter(
          center: const Offset(100, 110),
          width: 11,
          height: 8 + 6 * sin(pose.time * 4 * pi).abs(),
        );
        canvas
          ..drawOval(box, _fill(AvatarColors.mouth))
          ..drawOval(box, lip..strokeWidth = 1.8);
      case 'laugh' || 'grin':
        final low = kind == 'laugh' ? 20.0 : 13.0;
        final open = Path()
          ..moveTo(86, 105)
          ..quadraticBezierTo(100, 109, 114, 105)
          ..quadraticBezierTo(112, 105 + low, 100, 105 + low * 0.9)
          ..quadraticBezierTo(88, 105 + low, 86, 105)
          ..close();
        canvas.drawPath(open, _fill(AvatarColors.mouth));
        _inside(open, () {
          canvas.drawRect(
            Rect.fromLTRB(80, 100, 120, kind == 'laugh' ? 110.5 : 120),
            _fill(AvatarColors.light),
          );
          if (kind == 'laugh') {
            canvas.drawOval(
              const Rect.fromLTRB(91, 115, 110, 130),
              _fill(AvatarColors.tongue),
            );
          }
        });
        canvas.drawPath(open, lip..strokeWidth = 1.8);
      case 'smirk':
        canvas.drawPath(
          Path()
            ..moveTo(90, 110)
            ..quadraticBezierTo(103, 113, 111, 104.5),
          lip,
        );
      case 'calm':
        canvas.drawPath(
          Path()
            ..moveTo(92, 109)
            ..quadraticBezierTo(100, 111, 108, 109),
          lip,
        );
      default:
        canvas.drawPath(
          Path()
            ..moveTo(88, 106)
            ..quadraticBezierTo(100, 117, 112, 106),
          lip,
        );
    }
  }

  void _beard() {
    final kind = avatar[AvatarPart.beard];
    if (kind == 'none') return;
    final colour = _dark(hair, 0.06);
    final jaw = Path()
      ..moveTo(60, 82)
      ..quadraticBezierTo(66, 100, 80, 101)
      ..quadraticBezierTo(100, 94, 120, 101)
      ..quadraticBezierTo(134, 100, 140, 82)
      ..lineTo(142, 130)
      ..lineTo(58, 130)
      ..close();
    final moustache = Path()
      ..moveTo(100, 100.5)
      ..quadraticBezierTo(90, 97, 83, 106)
      ..quadraticBezierTo(92, 107.5, 100, 104)
      ..quadraticBezierTo(108, 107.5, 117, 106)
      ..quadraticBezierTo(110, 97, 100, 100.5)
      ..close();
    switch (kind) {
      case 'stubble':
        _inside(
          Path.combine(PathOperation.intersect, _skull, jaw),
          () => canvas.drawPaint(_fill(colour.withValues(alpha: 0.24))),
        );
      case 'full':
        final beard = Path.combine(
          PathOperation.union,
          Path.combine(PathOperation.intersect, _skull, jaw),
          Path()..addOval(const Rect.fromLTRB(76, 104, 124, 132)),
        );
        _shape(beard, colour);
        _shape(moustache, _light(colour, 0.05));
      case 'goatee':
        _shape(Path()..addOval(const Rect.fromLTRB(88, 112, 112, 129)), colour);
        _shape(moustache, colour);
      default:
        _shape(moustache, colour);
    }
  }

  // ---------------------------------------------------------------- Hair

  /// A cap of hair with [line] as its lower edge, from right to left.
  Path _cap(
    void Function(Path path) line, {
    double high = 27,
    double ear = 84,
  }) {
    final path = Path()
      ..moveTo(59, ear)
      ..cubicTo(50, high + 22, 66, high - 3, 100, high - 3)
      ..cubicTo(134, high - 3, 150, high + 22, 141, ear)
      ..quadraticBezierTo(137, 78, 135, 68);
    line(path);
    return path..close();
  }

  static void _roundLine(Path path) => path
    ..quadraticBezierTo(122, 52, 100, 52)
    ..quadraticBezierTo(78, 52, 65, 68)
    ..quadraticBezierTo(63, 78, 59, 84);

  /// Parted on one side, falling over the forehead.
  static void _sideLine(Path path) => path
    ..quadraticBezierTo(128, 58, 112, 52)
    ..quadraticBezierTo(104, 48, 101, 44)
    ..quadraticBezierTo(92, 62, 66, 66)
    ..quadraticBezierTo(63, 78, 59, 84);

  static void _middleLine(Path path) => path
    ..quadraticBezierTo(120, 58, 100, 42)
    ..quadraticBezierTo(80, 58, 65, 68)
    ..quadraticBezierTo(62, 78, 59, 84);

  static void _fringe(Path path) => path
    ..quadraticBezierTo(126, 70, 117, 66)
    ..quadraticBezierTo(108, 71, 100, 66)
    ..quadraticBezierTo(91, 71, 83, 66)
    ..quadraticBezierTo(74, 71, 65, 68)
    ..quadraticBezierTo(62, 78, 59, 84);

  void _strands(List<Path> lines, {double width = 2}) {
    for (final line in lines) {
      canvas.drawPath(
        line,
        _line(_light(hair, 0.22).withValues(alpha: 0.7), width),
      );
    }
  }

  static Path _curve(Offset a, Offset b, Offset c) => Path()
    ..moveTo(a.dx, a.dy)
    ..quadraticBezierTo(b.dx, b.dy, c.dx, c.dy);

  void _hairBehind() {
    switch (_hair) {
      case 'bob':
        _shape(
          Path()
            ..moveTo(100, 26)
            ..cubicTo(40, 24, 50, 90, 50, 122)
            ..quadraticBezierTo(50, 136, 66, 134)
            ..lineTo(134, 134)
            ..quadraticBezierTo(150, 136, 150, 122)
            ..cubicTo(150, 90, 160, 24, 100, 26)
            ..close(),
          _dark(hair, 0.14),
        );
      case 'straight':
        _shape(
          Path()
            ..moveTo(100, 26)
            ..cubicTo(40, 24, 50, 100, 47, 198)
            ..quadraticBezierTo(74, 208, 100, 200)
            ..quadraticBezierTo(126, 208, 153, 198)
            ..cubicTo(150, 100, 160, 24, 100, 26)
            ..close(),
          _dark(hair, 0.14),
        );
      case 'wavy':
        final left = Path()
          ..moveTo(101, 25)
          ..cubicTo(44, 22, 56, 82, 48, 98)
          ..cubicTo(38, 114, 52, 126, 44, 142)
          ..cubicTo(36, 158, 50, 168, 46, 184)
          ..quadraticBezierTo(62, 200, 80, 190)
          ..lineTo(101, 192)
          ..close();
        _shape(
          Path.combine(PathOperation.union, left, _mirror(left)),
          _dark(hair, 0.14),
        );
      case 'ponytail':
        _shape(
          Path()
            ..moveTo(122, 32)
            ..cubicTo(170, 20, 178, 82, 160, 120)
            ..cubicTo(154, 138, 160, 150, 166, 158)
            ..cubicTo(142, 162, 134, 136, 142, 110)
            ..cubicTo(148, 84, 142, 60, 122, 52)
            ..close(),
          _dark(hair, 0.08),
        );
      case 'pigtails':
        final tail = Path()
          ..moveTo(62, 66)
          ..cubicTo(28, 58, 24, 100, 34, 124)
          ..cubicTo(38, 140, 30, 150, 28, 158)
          ..cubicTo(50, 158, 58, 138, 54, 116)
          ..cubicTo(50, 98, 54, 84, 64, 80)
          ..close();
        _shape(tail, _dark(hair, 0.06));
        _shape(_mirror(tail), _dark(hair, 0.06));
      case 'afro':
        _shape(
          _circles([
            (100, 62, 52),
            for (var i = 0; i < 15; i++)
              (
                100 + 50 * cos(pi * 0.88 + i * pi * 1.24 / 14),
                64 + 46 * sin(pi * 0.88 + i * pi * 1.24 / 14),
                13,
              ),
          ]),
          _dark(hair, 0.1),
        );
      case 'bun':
        _shape(
          Path()..addOval(const Rect.fromLTRB(80, -4, 120, 34)),
          _dark(hair, 0.06),
        );
      case 'space_buns':
        for (final x in [62.0, 138.0]) {
          _shape(
            Path()..addOval(Rect.fromCircle(center: Offset(x, 28), radius: 18)),
            _dark(hair, 0.06),
          );
          _strands([
            Path()..addArc(
              Rect.fromCircle(center: Offset(x, 28), radius: 10),
              0.9 * pi,
              1.3 * pi,
            ),
          ]);
        }
      case 'braid':
        _shape(
          Path()
            ..moveTo(100, 26)
            ..cubicTo(42, 24, 54, 84, 54, 112)
            ..quadraticBezierTo(70, 134, 100, 130)
            ..lineTo(146, 122)
            ..cubicTo(148, 84, 158, 24, 100, 26)
            ..close(),
          _dark(hair, 0.14),
        );
    }
  }

  void _hairInFront() {
    switch (_hair) {
      case 'bald':
        canvas.drawPath(
          _curve(
            const Offset(80, 42),
            const Offset(90, 34),
            const Offset(103, 34),
          ),
          _line(AvatarColors.light.withValues(alpha: 0.5), 4),
        );
      case 'buzz':
        _shape(_cap(_roundLine, high: 30), Color.lerp(hair, skin, 0.22)!);
      case 'quiff':
        _shape(
          Path()
            ..moveTo(59, 84)
            ..cubicTo(51, 62, 52, 38, 68, 31)
            ..cubicTo(74, 12, 108, 8, 126, 20)
            ..quadraticBezierTo(138, 16, 142, 20)
            ..quadraticBezierTo(138, 25, 136, 29)
            ..cubicTo(148, 42, 147, 66, 141, 84)
            ..quadraticBezierTo(136, 76, 135, 62)
            ..cubicTo(130, 50, 122, 46, 112, 50)
            ..cubicTo(98, 56, 82, 54, 72, 50)
            ..quadraticBezierTo(65, 62, 65, 70)
            ..quadraticBezierTo(64, 78, 59, 84)
            ..close(),
          hair,
        );
        _strands([
          _curve(
            const Offset(74, 42),
            const Offset(88, 22),
            const Offset(116, 24),
          ),
          _curve(
            const Offset(84, 46),
            const Offset(100, 32),
            const Offset(126, 34),
          ),
        ]);
      case 'undercut':
        _shape(_cap(_roundLine, high: 31), Color.lerp(hair, skin, 0.35)!);
        _shape(
          Path()
            ..moveTo(66, 56)
            ..cubicTo(56, 26, 84, 4, 116, 10)
            ..cubicTo(142, 14, 148, 36, 134, 54)
            ..cubicTo(122, 40, 106, 46, 96, 50)
            ..cubicTo(86, 54, 76, 50, 66, 56)
            ..close(),
          hair,
        );
        _strands([
          _curve(
            const Offset(74, 46),
            const Offset(82, 20),
            const Offset(118, 20),
          ),
          _curve(
            const Offset(90, 46),
            const Offset(102, 28),
            const Offset(130, 34),
          ),
        ]);
      case 'mohawk':
        _shape(_cap(_roundLine, high: 31), Color.lerp(hair, skin, 0.5)!);
        _shape(
          Path()
            ..moveTo(84, 54)
            ..lineTo(78, 20)
            ..lineTo(88, 24)
            ..lineTo(90, -2)
            ..lineTo(99, 14)
            ..lineTo(106, -4)
            ..lineTo(111, 20)
            ..lineTo(122, 12)
            ..lineTo(116, 54)
            ..quadraticBezierTo(100, 46, 84, 54)
            ..close(),
          hair,
        );
      case 'spiky':
        final path = Path()..moveTo(59, 84);
        const tips = [
          (48.0, 54.0, 60.0, 44.0),
          (56.0, 24.0, 74.0, 30.0),
          (78.0, 6.0, 92.0, 22.0),
          (104.0, 2.0, 112.0, 22.0),
          (130.0, 8.0, 130.0, 32.0),
          (152.0, 30.0, 142.0, 50.0),
        ];
        for (final (tx, ty, x, y) in tips) {
          path
            ..lineTo(tx, ty)
            ..lineTo(x, y);
        }
        path
          ..lineTo(141, 84)
          ..quadraticBezierTo(136, 76, 135, 62)
          ..lineTo(122, 50)
          ..lineTo(114, 60)
          ..lineTo(104, 49)
          ..lineTo(94, 61)
          ..lineTo(84, 50)
          ..lineTo(74, 60)
          ..lineTo(65, 62)
          ..quadraticBezierTo(64, 76, 59, 84)
          ..close();
        _shape(path, hair);
      case 'curly' || 'afro':
        final big = _hair == 'afro';
        _shape(
          _circles([
            for (var i = 0; i < 9; i++)
              (
                100 + 38 * cos(pi + i * pi / 8),
                60 + (big ? 24 : 27) * sin(pi + i * pi / 8),
                big ? 12 : 13.5,
              ),
            (84, 40, 15),
            (100, 35, 15),
            (116, 40, 15),
            (61, 72, 7.5),
            (139, 72, 7.5),
          ]),
          hair,
        );
        _strands([
          for (final (x, y) in const [
            (72.0, 42.0),
            (90.0, 30.0),
            (110.0, 32.0),
            (128.0, 44.0),
            (100.0, 46.0),
          ])
            Path()..addArc(
              Rect.fromCircle(center: Offset(x, y), radius: 5.5),
              0.9 * pi,
              1.2 * pi,
            ),
        ]);
      case 'side_part':
        _shape(_cap(_sideLine, high: 24), hair);
        _strands([
          _curve(
            const Offset(99, 40),
            const Offset(84, 50),
            const Offset(68, 56),
          ),
          _curve(
            const Offset(104, 36),
            const Offset(124, 38),
            const Offset(134, 54),
          ),
        ]);
      case 'bob' || 'space_buns':
        _shape(_cap(_fringe, high: 25), hair);
        _strands([
          for (final x in [78.0, 92.0, 108.0, 122.0])
            _curve(
              Offset(100 + (x - 100) * 0.7, 36),
              Offset(x, 46),
              Offset(x + (x - 100) * 0.1, 60),
            ),
        ], width: 1.6);
      case 'straight' || 'wavy' || 'braid':
        _shape(
          _cap(_hair == 'straight' ? _middleLine : _sideLine, high: 24),
          hair,
        );
        // Locks beside the face.
        final lock = Path()
          ..moveTo(58, 62)
          ..cubicTo(50, 84, 56, 104, 53, 128)
          ..quadraticBezierTo(62, 124, 64, 110)
          ..cubicTo(66, 92, 63, 78, 67, 64)
          ..close();
        _shape(lock, hair);
        _shape(_mirror(lock), hair);
        _strands([
          _curve(
            const Offset(96, 36),
            const Offset(74, 40),
            const Offset(63, 62),
          ),
          _curve(
            const Offset(106, 36),
            const Offset(126, 40),
            const Offset(137, 62),
          ),
        ]);
        if (_hair == 'braid') _braid();
      default:
        // Combed back: bun, ponytail and pigtails.
        _shape(_cap(_middleLine, high: 25), hair);
        _strands([
          for (final x in [72.0, 86.0, 114.0, 128.0])
            _curve(
              Offset(x, 50),
              Offset(100 + (x - 100) * 0.9, 38),
              Offset(100 + (x - 100) * 0.5, 30),
            ),
        ], width: 1.6);
        final tie = _line(AvatarColors.ruby, 4.4);
        if (_hair == 'bun') {
          canvas.drawArc(
            const Rect.fromLTRB(84, 22, 116, 36),
            0.1 * pi,
            0.8 * pi,
            false,
            tie,
          );
        } else if (_hair == 'pigtails') {
          canvas
            ..drawCircle(const Offset(58, 72), 4.6, _fill(AvatarColors.ruby))
            ..drawCircle(const Offset(142, 72), 4.6, _fill(AvatarColors.ruby));
        } else {
          canvas.drawLine(const Offset(128, 33), const Offset(133, 44), tie);
        }
    }
  }

  void _braid() {
    for (var i = 5; i >= 0; i--) {
      final y = 128.0 + i * 13;
      _shape(
        Path()
          ..moveTo(135, y - 9)
          ..quadraticBezierTo(151 - i * 0.8, y - 4, 145, y + 7)
          ..quadraticBezierTo(138, y + 11, 131, y + 6)
          ..quadraticBezierTo(122 + i * 0.8, y - 2, 135, y - 9)
          ..close(),
        i.isEven ? hair : _light(hair, 0.08),
      );
    }
    canvas.drawLine(
      const Offset(133, 205),
      const Offset(144, 205),
      _line(AvatarColors.ruby, 4.4),
    );
    _shape(
      Path()
        ..moveTo(134, 208)
        ..lineTo(143, 208)
        ..lineTo(141, 222)
        ..lineTo(136, 222)
        ..close(),
      hair,
    );
  }

  // ------------------------------------------------- Glasses and hats

  void _glasses() {
    final kind = avatar[AvatarPart.glasses];
    if (kind == 'none') return;
    final frame = _line(
      kind == 'stars' ? AvatarColors.gold : AvatarColors.ink,
      kind == 'round' ? 2.2 : 2.8,
    );
    canvas
      ..drawPath(
        _curve(
          const Offset(94, 80),
          const Offset(100, 76),
          const Offset(106, 80),
        ),
        frame,
      )
      ..drawLine(const Offset(71, 79), const Offset(61, 77), frame)
      ..drawLine(const Offset(129, 79), const Offset(139, 77), frame);
    for (final x in [82.5, 117.5]) {
      final centre = Offset(x, 82);
      final lens = switch (kind) {
        'round' =>
          Path()..addOval(Rect.fromCircle(center: centre, radius: 12.6)),
        'stars' => _starPath(centre, 17),
        'sunglasses' =>
          Path()..addRRect(
            RRect.fromRectAndCorners(
              Rect.fromCenter(center: centre, width: 27, height: 20),
              topLeft: const Radius.circular(5),
              topRight: const Radius.circular(5),
              bottomLeft: const Radius.circular(11),
              bottomRight: const Radius.circular(11),
            ),
          ),
        _ =>
          Path()..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: centre, width: 26, height: 20),
              const Radius.circular(5),
            ),
          ),
      };
      final dark = kind == 'sunglasses' || kind == 'stars';
      canvas
        ..drawPath(
          lens,
          _fill(
            dark
                ? (kind == 'stars' ? AvatarColors.ruby : AvatarColors.lens)
                      .withValues(alpha: 0.88)
                : AvatarColors.light.withValues(alpha: 0.16),
          ),
        )
        ..drawPath(lens, frame)
        ..drawLine(
          centre + const Offset(-6, -1),
          centre + const Offset(-2, -5),
          _line(AvatarColors.light.withValues(alpha: 0.75), 2),
        );
    }
  }

  void _hatOn() {
    switch (_hat) {
      case 'cap':
        _shape(
          Path()
            ..moveTo(56, 56)
            ..cubicTo(54, 8, 146, 8, 144, 56)
            ..quadraticBezierTo(100, 44, 56, 56)
            ..close(),
          cloth,
        );
        _shape(
          Path()
            ..moveTo(58, 54)
            ..quadraticBezierTo(100, 40, 142, 54)
            ..quadraticBezierTo(150, 62, 142, 64)
            ..quadraticBezierTo(100, 50, 58, 64)
            ..quadraticBezierTo(50, 62, 58, 54)
            ..close(),
          _dark(cloth, 0.2),
        );
        canvas.drawCircle(const Offset(100, 20), 3, _fill(_dark(cloth, 0.3)));
        _star(const Offset(100, 35), 8, _light(cloth, 0.75));
      case 'beanie':
        _shape(
          Path()..addOval(const Rect.fromLTRB(90, 2, 110, 21)),
          _light(cloth, 0.5),
        );
        _shape(
          Path()
            ..moveTo(57, 54)
            ..cubicTo(56, 2, 144, 2, 143, 54)
            ..close(),
          cloth,
        );
        for (final x in [72.0, 86.0, 100.0, 114.0, 128.0]) {
          canvas.drawPath(
            _curve(
              Offset(100 + (x - 100) * 0.35, 17),
              Offset(100 + (x - 100) * 0.9, 28),
              Offset(x, 46),
            ),
            _line(_dark(cloth, 0.2), 1.6),
          );
        }
        _shape(
          Path()..addRRect(
            RRect.fromLTRBR(54, 44, 146, 61, const Radius.circular(8)),
          ),
          _light(cloth, 0.2),
        );
      case 'headphones':
        canvas
          ..drawArc(
            const Rect.fromLTRB(55, 19, 145, 130),
            1.08 * pi,
            0.84 * pi,
            false,
            _line(AvatarColors.ink, 8),
          )
          ..drawArc(
            const Rect.fromLTRB(55, 19, 145, 130),
            1.08 * pi,
            0.84 * pi,
            false,
            _line(_light(AvatarColors.ink, 0.25), 3),
          );
        for (final x in [57.0, 143.0]) {
          _shape(
            Path()..addRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset(x, 82), width: 17, height: 31),
                const Radius.circular(8),
              ),
            ),
            _light(AvatarColors.ink, 0.12),
          );
          canvas.drawCircle(Offset(x, 82), 4, _fill(AvatarColors.gold));
        }
      case 'party':
        final cone = Path()
          ..moveTo(106, -32)
          ..lineTo(128, 34)
          ..quadraticBezierTo(104, 44, 78, 36)
          ..close();
        _shape(cone, AvatarColors.cloth['purple']!);
        _inside(cone, () {
          for (final (i, y) in [-8.0, 8.0, 24.0].indexed) {
            canvas.drawLine(
              Offset(70, y + 8),
              Offset(140, y - 4),
              _line(
                i.isEven ? AvatarColors.gold : AvatarColors.cloth['sky']!,
                5,
              ),
            );
          }
        });
        _star(const Offset(106, -32), 9, AvatarColors.gold);
      case 'crown':
        _shape(
          Path()
            ..moveTo(68, 42)
            ..lineTo(62, 4)
            ..lineTo(80, 20)
            ..lineTo(100, -8)
            ..lineTo(120, 20)
            ..lineTo(138, 4)
            ..lineTo(132, 42)
            ..quadraticBezierTo(100, 33, 68, 42)
            ..close(),
          AvatarColors.gold,
        );
        for (final (x, y, r) in const [
          (100.0, 24.0, 5.0),
          (80.0, 30.0, 3.4),
          (120.0, 30.0, 3.4),
        ]) {
          _shape(
            Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
            AvatarColors.ruby,
          );
        }
        for (final (x, y) in const [(62.0, 4.0), (100.0, -8.0), (138.0, 4.0)]) {
          _shape(
            Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: 4)),
            _light(AvatarColors.gold, 0.4),
          );
        }
    }
  }

  static Path _starPath(Offset centre, double r) => Path()
    ..addPolygon([
      for (var i = 0; i < 10; i++)
        centre +
            Offset(sin(i * pi / 5), -cos(i * pi / 5)) *
                (i.isEven ? r : r * 0.5),
    ], true);

  void _star(Offset centre, double r, Color color) =>
      canvas.drawPath(_starPath(centre, r), _fill(color));

  void _heart(Offset at, double r, Color color) => canvas.drawPath(
    Path()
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
      ..close(),
    _fill(color),
  );
}
