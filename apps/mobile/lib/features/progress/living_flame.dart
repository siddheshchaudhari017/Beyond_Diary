import 'dart:async';
import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A fire that never stops: it bursts into life, licks, throws sparks and
/// flares up when touched. It is drawn, so it stays sharp at any size.
class LivingFlame extends StatefulWidget {
  const LivingFlame({
    required this.power,
    required this.label,
    this.height = 260,
    this.child,
    super.key,
  });

  /// From 0, only just burning, to 1, a great fire.
  final double power;
  final double height;

  /// Read aloud for the touch that makes it flare up.
  final String label;

  /// Stands in the heart of the fire.
  final Widget? child;

  @override
  State<LivingFlame> createState() => _LivingFlameState();
}

class _LivingFlameState extends State<LivingFlame>
    with SingleTickerProviderStateMixin {
  /// Shown when motion is reduced: a moment with well-shaped flames.
  static const _still = 7.3;

  /// In seconds since the fire was lit.
  final _time = ValueNotifier<double>(_still);
  late final Ticker _ticker = createTicker(
    (elapsed) => _time.value = elapsed.inMicroseconds / 1e6,
  );
  double _flaredAt = -10;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final alive = AppMotion.alive(context);
    if (alive && !_ticker.isActive) {
      _time.value = 0;
      _flaredAt = 0.25;
      _ticker.start();
    } else if (!alive && _ticker.isActive) {
      _ticker.stop();
      _time.value = _still;
      _flaredAt = -10;
    }
  }

  void _flare() {
    unawaited(HapticFeedback.mediumImpact());
    if (_ticker.isActive) _flaredAt = _time.value;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    excludeSemantics: true,
    onTap: _flare,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _flare,
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _FlamePainter(_time, () => _flaredAt, widget.power),
            child: Align(
              alignment: const Alignment(0, 0.62),
              child: ValueListenableBuilder(
                valueListenable: _time,
                builder: (_, time, child) => Transform.scale(
                  scale:
                      _ignite(time) *
                      (1 + 0.04 * sin(time * 5) + 0.25 * _flareOf(time)),
                  child: child,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  double _flareOf(double time) => _flareStrength(time - _flaredAt);
}

/// Shoots past its size once and settles.
double _ignite(double time) =>
    Curves.elasticOut.transform((time / 1.4).clamp(0.0, 1.0));

/// Rises at once and falls away within two seconds.
double _flareStrength(double since) => since < 0 || since > 2
    ? 0
    : since < 0.12
    ? since / 0.12
    : pow(1 - (since - 0.12) / 1.88, 2).toDouble();

class _FlamePainter extends CustomPainter {
  _FlamePainter(this.time, this.flaredAt, this.power) : super(repaint: time);

  final ValueNotifier<double> time;
  final double Function() flaredAt;
  final double power;

  /// Uneven movement that never repeats visibly, from -1 to 1.
  static double _noise(double t, double seed) =>
      0.5 * sin(t * 2.1 + seed * 12.9) +
      0.3 * sin(t * 4.7 + seed * 78.2) +
      0.2 * sin(t * 8.3 + seed * 37.7);

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final flare = _flareStrength(t - flaredAt());
    final lit = _ignite(t);
    final grow = (0.62 + 0.38 * power) * (1 + 0.2 * flare) * lit;
    // The fire is drawn 200 wide and 230 high, standing on (0, 0).
    final unit = size.height / 268;
    canvas
      ..translate(size.width / 2, size.height - 22 * unit)
      ..scale(unit);

    _light(canvas, t, flare, lit);
    _wave(canvas, t);
    _sparks(canvas, t, flare, lit, behind: true);
    canvas
      ..save()
      ..scale(grow * (1 - 0.05 * flare), grow);
    _layer(canvas, t, FireColors.outer, FireColors.middle, 1, 1, 1);
    _licks(canvas, t, FireColors.outer);
    _layer(canvas, t, FireColors.middle, FireColors.inner, 0.8, 0.8, 2);
    _layer(canvas, t, FireColors.inner, FireColors.core, 0.6, 0.6, 3);
    _layer(canvas, t, FireColors.core, FireColors.core, 0.36, 0.36, 4);
    canvas.restore();
    _sparks(canvas, t, flare, lit, behind: false);
  }

  void _light(Canvas canvas, double t, double flare, double lit) {
    final radius =
        (128 + 9 * _noise(t * 1.6, 5) + 46 * flare) * lit * (0.7 + 0.3 * power);
    if (radius <= 0) return;
    const centre = Offset(0, -92);
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            FireColors.glow.withValues(alpha: 0.42 + 0.25 * flare),
            FireColors.glow.withValues(alpha: 0.14),
            FireColors.glow.withValues(alpha: 0),
          ],
          stops: const [0, 0.6, 1],
        ).createShader(Rect.fromCircle(center: centre, radius: radius)),
    );
  }

  /// A ring that runs outwards when the fire flares up.
  void _wave(Canvas canvas, double t) {
    final since = (t - flaredAt()) / 0.8;
    if (since <= 0 || since >= 1) return;
    canvas.drawCircle(
      const Offset(0, -80),
      40 + 130 * Curves.easeOut.transform(since),
      Paint()
        ..color = FireColors.inner.withValues(alpha: 0.7 * (1 - since))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10 * (1 - since),
    );
  }

  /// One colour of the fire: a round bowl with tongues that grow and sway.
  void _layer(
    Canvas canvas,
    double t,
    Color top,
    Color bottom,
    double wide,
    double high,
    double seed,
  ) {
    final half = 82.0 * wide;
    final height = 218.0 * high;
    final path = Path()
      ..addOval(Rect.fromLTRB(-half, -half * 1.28, half, half * 0.16));
    // Place across the bowl, share of the height, share of the width.
    const tongues = [
      (-0.80, 0.50, 0.30),
      (0.80, 0.54, 0.30),
      (-0.50, 0.70, 0.42),
      (0.48, 0.76, 0.42),
      (-0.10, 1.00, 0.62),
    ];
    for (final (i, (x, share, width)) in tongues.indexed) {
      final beat = _noise(t * 1.5, seed + i * 0.31);
      final sway = _noise(t * 1.15, seed * 3 + i * 0.7);
      final foot = Offset(x * half * 0.86, -half * 0.42);
      final tip = Offset(
        x * half * 1.02 + sway * 20 * wide,
        -height * share * (0.9 + 0.17 * beat),
      );
      final side = half * width;
      final middle = (foot.dy + tip.dy) / 2;
      final bend = sway * 12 * wide;
      path.addPath(
        Path()
          ..moveTo(foot.dx - side, foot.dy)
          ..cubicTo(
            foot.dx - side * 1.15,
            middle,
            tip.dx - side * 0.12 - bend,
            middle - side * 0.2,
            tip.dx,
            tip.dy,
          )
          ..cubicTo(
            tip.dx + side * 0.34 - bend,
            middle - side * 0.1,
            foot.dx + side * 1.2,
            middle,
            foot.dx + side,
            foot.dy,
          )
          ..close(),
        Offset.zero,
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, top, bottom],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromLTRB(-half, -height, half, 0)),
    );
  }

  /// Pieces that tear off the top and burn out.
  void _licks(Canvas canvas, double t, Color color) {
    for (var i = 0; i < 7; i++) {
      final life = (t * (0.55 + 0.09 * i) + i * 0.37) % 1;
      final side = (i * 0.618) % 1 * 2 - 1;
      final at = Offset(
        side * 62 * (1 - 0.35 * life) + 9 * sin(life * 9 + i),
        -118 - 24 * (1 - side.abs()) - 104 * life,
      );
      final r = 10.5 * (1 - life) * sin(min(1, life * 5) * pi / 2);
      if (r <= 0.3) continue;
      canvas.drawPath(
        Path()
          ..moveTo(at.dx + 3 * sin(t * 6 + i), at.dy - r * 2.3)
          ..quadraticBezierTo(at.dx + r * 1.5, at.dy, at.dx, at.dy + r)
          ..quadraticBezierTo(
            at.dx - r * 1.5,
            at.dy,
            at.dx + 3 * sin(t * 6 + i),
            at.dy - r * 2.3,
          )
          ..close(),
        Paint()..color = i.isEven ? color : FireColors.middle,
      );
    }
  }

  void _sparks(
    Canvas canvas,
    double t,
    double flare,
    double lit, {
    required bool behind,
  }) {
    final count = (14 + 16 * power + 26 * flare).round();
    for (var i = behind ? 0 : 1; i < count; i += 2) {
      final a = (i * 0.618034) % 1;
      final b = (i * 0.754877) % 1;
      final life = (t * (0.32 + 0.4 * b) + a) % 1;
      final spread = 42 + 78 * life * (1 + 0.4 * flare);
      final at = Offset(
        (a * 2 - 1) * spread + 13 * sin(t * 2.4 + i),
        -34 - 212 * life * (0.7 + 0.4 * b),
      );
      final r = (1.4 + 2.6 * b) * (1 - 0.6 * life) * lit;
      final shine = (sin(life * pi) * (0.75 + 0.25 * sin(t * 14 + i))).clamp(
        0.0,
        1.0,
      );
      canvas.drawCircle(
        at,
        max(0, r),
        Paint()
          ..color = (i % 3 == 0 ? FireColors.inner : FireColors.middle)
              .withValues(alpha: shine),
      );
    }
  }

  @override
  bool shouldRepaint(_FlamePainter old) => old.power != power;
}
