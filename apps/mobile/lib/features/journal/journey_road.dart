import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_painter.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:flutter/widgets.dart';

/// The shape of the road and where a sign stands on it.
///
/// A place is given as its distance: 0 is the sign the character points at, 1 and 2
/// are the next ones towards the horizon, and -1 has just been passed. The
/// road keeps its shape; everything on it moves with the distance. Lengths are
/// for a scene 390 wide, measured from the foot of sign 0.
abstract final class JourneyRoad {
  static const width = 390.0;
  static const footX = 200.0;

  /// From the middle of a sign to its corner, and from there to the ground.
  static const signRadius = 58.0;
  static const post = 46.0;

  static const near = -2.3;
  static const far = 3.7;

  // distance, x and y of the middle of the road, and the size of things there.
  static const _road = [
    (-2.4, 520.0, 196.0, 1.4),
    (-1.75, 300.0, 170.0, 1.3),
    (-1.25, 138.0, 136.0, 1.2),
    (-0.88, 66.0, 92.0, 1.12),
    (-0.5, 104.0, 55.0, 1.06),
    (0.0, 200.0, 33.0, 1.0),
    (1.0, 296.0, 2.0, 0.66),
    (2.0, 358.0, -64.0, 0.46),
    (2.6, 398.0, -98.0, 0.35),
    (3.1, 372.0, -124.0, 0.25),
    (3.8, 296.0, -146.0, 0.12),
  ];

  static double _along(
    double d,
    double Function((double, double, double, double)) of,
  ) {
    var i = 0;
    while (i < _road.length - 2 && d > _road[i + 1].$1) {
      i++;
    }
    double slope(int k) {
      final a = max(k - 1, 0);
      final b = min(k + 1, _road.length - 1);
      return (of(_road[b]) - of(_road[a])) / (_road[b].$1 - _road[a].$1);
    }

    final span = _road[i + 1].$1 - _road[i].$1;
    final t = ((d - _road[i].$1) / span).clamp(0.0, 1.0);
    final t2 = t * t;
    final t3 = t2 * t;
    return of(_road[i]) * (2 * t3 - 3 * t2 + 1) +
        slope(i) * span * (t3 - 2 * t2 + t) +
        of(_road[i + 1]) * (3 * t2 - 2 * t3) +
        slope(i + 1) * span * (t3 - t2);
  }

  static double scale(double d) => _along(d, (p) => p.$4);
  static Offset middle(double d) =>
      Offset(_along(d, (p) => p.$2), _along(d, (p) => p.$3));

  /// A point beside the road. The ground is seen at an angle, so the same
  /// distance looks shorter towards the horizon than to the side.
  static Offset beside(double d, double distance) {
    const flat = 0.5;
    final way = middle(d + 0.02) - middle(d - 0.02);
    final onGround = Offset(way.dx, way.dy / flat);
    final length = onGround.distance;
    final out = Offset(onGround.dy, -onGround.dx) / (length == 0 ? 1 : length);
    return middle(d) + Offset(out.dx, out.dy * flat) * distance * scale(d);
  }

  /// Where the post of a sign meets the ground.
  static Offset foot(double d) => middle(d) - Offset(0, 33 * scale(d));

  static Path strip(double from, double to, double left, double right, int n) {
    final path = Path();
    for (var i = 0; i <= n; i++) {
      final p = beside(from + (to - from) * i / n, left);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    for (var i = n; i >= 0; i--) {
      final p = beside(from + (to - from) * i / n, right);
      path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  static const _half = 58.0;
  static final surface = strip(far, near, -_half, _half, 160);
  static final curb = strip(far, near, -_half - 9, _half + 9, 160);
}

/// Everything of the scene behind and on the road, except the signs.
class JourneyPainter extends CustomPainter {
  JourneyPainter({
    required this.position,
    required this.clock,
    required this.feelingAt,
    required this.avatar,
    required this.colors,
    required this.sky,
    required this.foot,
    required this.scale,
    required super.repaint,
  });

  /// How many signs have been passed, with the part of the next one.
  final double Function() position;

  /// From 0 to 1, again and again. Stands still when motion is reduced.
  final Animation<double> clock;
  final Feeling? Function(int stop) feelingAt;
  final JourneyColors colors;
  final Color sky;

  /// Who walks along the road.
  final Avatar avatar;

  /// The foot of the first sign on the screen, and the size of the scene.
  final Offset foot;
  final double scale;

  static Paint _fill(Color color) => Paint()..color = color;

  /// Runs five times in each round of the clock. Only the clouds are slower.
  double get _time => (clock.value * 5) % 1;

  @override
  void paint(Canvas canvas, Size size) {
    final at = position();
    final horizon = foot.dy - 132 * scale;
    canvas.clipRect(Offset.zero & size);
    _sky(canvas, size, horizon, at);
    _hills(canvas, size, horizon, at);

    canvas
      ..save()
      ..translate(foot.dx - JourneyRoad.footX * scale, foot.dy)
      ..scale(scale);
    _scenery(canvas, at, behind: true);
    _person(canvas, at);
    _road(canvas, at);
    _scenery(canvas, at, behind: false);
    _glow(canvas, at);
    canvas.restore();
  }

  void _sky(Canvas canvas, Size size, double horizon, double at) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [sky, colors.skyLow],
        ).createShader(Rect.fromLTRB(0, 0, size.width, horizon + 20)),
    );
    if (colors.night) {
      final random = Random(7);
      for (var i = 0; i < 46; i++) {
        final star = Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * horizon,
        );
        final shine = 0.45 + 0.4 * sin((_time * 5 + i * 0.37) * 2 * pi);
        canvas.drawCircle(
          star,
          0.7 + random.nextDouble() * 1.1,
          _fill(colors.lane.withValues(alpha: shine)),
        );
      }
    }
    for (var i = 0; i < 4; i++) {
      final wide = size.width + 180;
      final x =
          (i * wide / 4 + clock.value * wide - at * (14 + i * 5)) % wide - 90;
      final y = horizon * (0.16 + 0.24 * ((i * 0.618) % 1) * 2);
      _cloud(canvas, Offset(x, y), 0.8 + 0.25 * (i % 3));
    }
  }

  void _cloud(Canvas canvas, Offset at, double grow) {
    final paint = _fill(
      colors.cloud.withValues(alpha: colors.night ? .28 : .8),
    );
    final cloud = Path()
      ..addOval(Rect.fromCircle(center: at, radius: 15 * grow))
      ..addOval(
        Rect.fromCircle(center: at + Offset(18, 5) * grow, radius: 11 * grow),
      )
      ..addOval(
        Rect.fromCircle(center: at + Offset(-18, 6) * grow, radius: 10 * grow),
      )
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(-28, 4, 29, 16).shift(at / grow),
          const Radius.circular(8),
        ).scaled(grow),
      );
    canvas.drawPath(cloud, paint);
  }

  void _hills(Canvas canvas, Size size, double horizon, double at) {
    void hill(Color color, double top, double height, double turns, double by) {
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width + 8; x += 8) {
        final u = x / size.width * turns * 2 * pi + by;
        path.lineTo(
          x,
          top - height * (0.5 + 0.35 * sin(u) + 0.15 * sin(2.3 * u + 1)),
        );
      }
      canvas.drawPath(
        path
          ..lineTo(size.width + 8, size.height)
          ..close(),
        _fill(color),
      );
    }

    hill(colors.hillFar, horizon + 6 * scale, 46 * scale, 1.3, at * 0.10);
    hill(colors.hillNear, horizon + 22 * scale, 34 * scale, 0.9, 2 + at * 0.22);
    final ground = Path()
      ..moveTo(0, horizon + 26 * scale)
      ..quadraticBezierTo(
        size.width * 0.55,
        horizon + 4 * scale,
        size.width,
        horizon + 12 * scale,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      ground,
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [colors.ground, colors.groundLow],
            ).createShader(
              Rect.fromLTRB(0, horizon, size.width, foot.dy + 150 * scale),
            ),
    );
  }

  void _road(Canvas canvas, double at) {
    canvas
      ..drawPath(
        JourneyRoad.curb.shift(const Offset(0, 6)),
        _fill(colors.curbShade),
      )
      ..drawPath(JourneyRoad.curb, _fill(colors.curb))
      ..drawPath(
        JourneyRoad.surface,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.road, colors.roadLow],
          ).createShader(const Rect.fromLTRB(0, -140, 390, 190)),
      );
    // The broken line in the middle comes closer as the days go by.
    const every = 0.25;
    final lane = _fill(colors.lane.withValues(alpha: 0.92));
    final first = ((at + JourneyRoad.near) / every).floor();
    final last = ((at + JourneyRoad.far) / every).ceil();
    for (var i = first; i < last; i++) {
      final from = i * every - at;
      if (from < JourneyRoad.near || from + 0.13 > JourneyRoad.far) continue;
      canvas.drawPath(JourneyRoad.strip(from, from + 0.13, -3.2, 3.2, 5), lane);
    }
  }

  /// Trees, bushes, stones and flowers, always the same at the same place.
  void _scenery(Canvas canvas, double at, {required bool behind}) {
    const every = 0.42;
    final first = (at / every).floor();
    final last = ((at + 3.4) / every).floor();
    // The farthest first, so near things cover them.
    for (var i = last; i >= first; i--) {
      final random = Random(i * 7919 + 13);
      final outside = random.nextInt(5) < 2;
      final offset = 95 + random.nextDouble() * 50;
      final kind = random.nextInt(6);
      final grow = 0.85 + random.nextDouble() * 0.4;
      if (outside != behind) continue;
      final d = i * every + random.nextDouble() * 0.2 - at;
      // Where the road bends there is no room for them.
      if (behind && d < 0.35) continue;
      final appear =
          ((3.3 - d) / 0.5).clamp(0.0, 1.0) *
          (behind
              ? ((d - 0.35) / 0.25).clamp(0.0, 1.0)
              : ((d - 0.15) / 0.35).clamp(0.0, 1.0));
      if (appear == 0) continue;
      final place = JourneyRoad.beside(d, outside ? offset : -offset);
      canvas
        ..save()
        ..translate(place.dx, place.dy)
        ..scale(JourneyRoad.scale(d) * grow * appear);
      _thing(canvas, kind, i);
      canvas.restore();
    }
  }

  void _thing(Canvas canvas, int kind, int seed) {
    final wind = sin((_time * 4 + seed * 0.21) * 2 * pi) * 0.025;
    canvas.drawOval(
      const Rect.fromLTRB(-24, -5, 24, 6),
      _fill(JourneyColors.shadow.withValues(alpha: 0.12)),
    );
    final leaf = _fill(colors.leaf);
    final light = _fill(colors.leafLight);
    switch (kind) {
      case 0 || 1:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(-4, -30, 4, 2, const Radius.circular(3)),
            _fill(colors.trunk),
          )
          ..save()
          ..rotate(wind)
          ..drawOval(const Rect.fromLTRB(-22, -78, 22, -22), leaf)
          ..drawOval(const Rect.fromLTRB(-26, -56, 4, -22), leaf)
          ..drawOval(const Rect.fromLTRB(-2, -52, 27, -20), leaf)
          ..drawOval(const Rect.fromLTRB(-14, -73, 10, -46), light)
          ..restore();
      case 2:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(-3.5, -18, 3.5, 2, const Radius.circular(3)),
            _fill(colors.trunk),
          )
          ..save()
          ..rotate(wind);
        for (final (i, y) in [-12.0, -32.0, -50.0].indexed) {
          final half = 22.0 - i * 5;
          canvas.drawPath(
            Path()
              ..moveTo(-half, y)
              ..quadraticBezierTo(0, y + 7, half, y)
              ..lineTo(0, y - 32)
              ..close(),
            i.isEven ? leaf : light,
          );
        }
        canvas.restore();
      case 3:
        canvas
          ..drawOval(const Rect.fromLTRB(-24, -20, 4, 4), leaf)
          ..drawOval(const Rect.fromLTRB(-4, -18, 24, 4), leaf)
          ..drawOval(const Rect.fromLTRB(-15, -28, 14, 1), leaf)
          ..drawOval(const Rect.fromLTRB(-10, -25, 6, -11), light);
      case 4:
        canvas
          ..drawPath(
            Path()
              ..moveTo(-24, 3)
              ..quadraticBezierTo(-26, -14, -9, -20)
              ..quadraticBezierTo(12, -26, 21, -8)
              ..quadraticBezierTo(25, 1, 22, 3)
              ..close(),
            _fill(colors.rock),
          )
          ..drawPath(
            Path()
              ..moveTo(-14, -12)
              ..quadraticBezierTo(-6, -18, 6, -17),
            Paint()
              ..color = colors.curb.withValues(alpha: 0.5)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..strokeCap = StrokeCap.round,
          );
      default:
        for (final (i, x) in [-13.0, 0.0, 12.0].indexed) {
          final top = Offset(x + wind * 60, -15.0 - 5 * (i % 2));
          canvas.drawLine(
            Offset(x, 2),
            top,
            Paint()
              ..color = colors.leaf
              ..strokeWidth = 2.4
              ..strokeCap = StrokeCap.round,
          );
          final petal = _fill(
            [FlowerColors.rose, JourneyColors.sign, FlowerColors.white][i],
          );
          for (var n = 0; n < 5; n++) {
            canvas.drawCircle(
              top + Offset(cos(n * 0.4 * pi), sin(n * 0.4 * pi)) * 3.4,
              2.7,
              petal,
            );
          }
          canvas.drawCircle(top, 2.1, _fill(FlowerColors.heart));
        }
    }
  }

  /// The user's own character, pointing at the sign and feeling what was felt
  /// on that day. It takes a step while the road moves.
  void _person(Canvas canvas, double at) {
    final change = at - at.floorToDouble();
    final step = sin(change * pi);
    canvas
      ..save()
      ..translate(-44, -216 - 6 * step)
      ..scale(1.06);
    paintAvatar(
      canvas,
      avatar,
      poseOf(AvatarAction.point, _time, feeling: feelingAt(at.round())),
    );
    canvas.restore();
  }

  /// The light around the sign the character points at.
  void _glow(Canvas canvas, double at) {
    final still = 1 - ((at - at.round()).abs() * 3).clamp(0.0, 1.0);
    if (still == 0) return;
    final pulse = 0.5 + 0.5 * sin(_time * 6 * 2 * pi);
    const centre = Offset(
      JourneyRoad.footX,
      -JourneyRoad.post - JourneyRoad.signRadius,
    );
    final radius = 84 + 8 * pulse;
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            JourneyColors.glow.withValues(alpha: 0.75 * still),
            JourneyColors.glow.withValues(alpha: 0.4 * still),
            JourneyColors.glow.withValues(alpha: 0),
          ],
          stops: const [0.4, 0.62, 1],
        ).createShader(Rect.fromCircle(center: centre, radius: radius)),
    );
    canvas.drawOval(
      const Rect.fromLTRB(
        JourneyRoad.footX - 34,
        -9,
        JourneyRoad.footX + 34,
        11,
      ),
      Paint()
        ..color = JourneyColors.glow.withValues(alpha: 0.55 * still)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    final ray = Paint()
      ..color = JourneyColors.sign.withValues(alpha: still)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final angle in [-0.98, -0.72]) {
      final way = Offset(cos(angle), sin(angle));
      canvas.drawLine(
        centre + way * (54 + 3 * pulse),
        centre + way * (64 + 7 * pulse),
        ray,
      );
    }
  }

  @override
  bool shouldRepaint(JourneyPainter old) =>
      old.avatar != avatar ||
      old.foot != foot ||
      old.scale != scale ||
      old.colors != colors ||
      old.sky != sky ||
      old.clock != clock;
}

extension on RRect {
  RRect scaled(double by) => RRect.fromLTRBR(
    left * by,
    top * by,
    right * by,
    bottom * by,
    Radius.circular(tlRadiusX * by),
  );
}
