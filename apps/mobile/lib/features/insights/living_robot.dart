import 'dart:async';
import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// What the robot is busy with.
enum RobotMood { calm, reading, thinking, talking, caring }

/// What it can be asked to do.
enum RobotAction {
  wave(1900),
  dance(3200),
  jump(1500),
  spin(1400),
  love(2400);

  const RobotAction(this._length);

  final int _length;
}

/// The mentor from the board, drawn so that it can move. Its eyes follow the
/// finger or the mouse anywhere on the page, and a touch makes it play.
class LivingRobot extends StatefulWidget {
  const LivingRobot({
    this.mood = RobotMood.calm,
    this.look,
    this.height = 230,
    this.buttons = false,
    this.greets = false,
    super.key,
  });

  final RobotMood mood;

  /// Where to look, from -1 to 1. Null follows the pointer.
  final Offset? look;
  final double height;

  /// Whether the things it can do stand below it.
  final bool buttons;

  /// Whether it waves when it appears.
  final bool greets;

  @override
  State<LivingRobot> createState() => LivingRobotState();
}

class LivingRobotState extends State<LivingRobot>
    with TickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..addListener(_moveEyes);
  late final _acting = AnimationController(vsync: this);
  final _picture = GlobalKey();

  RobotAction? _action;
  int _turn = 0;
  Offset _eyes = Offset.zero;
  Offset? _pointer;
  Timer? _forget;
  bool _started = false;

  @visibleForTesting
  RobotAction? get action => _action;

  @visibleForTesting
  Offset get eyes => _eyes;

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AppMotion.alive(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
    if (!_started) {
      _started = true;
      if (widget.greets && AppMotion.alive(context)) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => perform(RobotAction.wave),
        );
      }
    }
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_follow);
    _forget?.cancel();
    _clock.dispose();
    _acting.dispose();
    super.dispose();
  }

  void _follow(PointerEvent event) {
    if (event is! PointerHoverEvent &&
        event is! PointerDownEvent &&
        event is! PointerMoveEvent) {
      return;
    }
    final box = _picture.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final away =
        box.globalToLocal(event.position) -
        Offset(box.size.width / 2, box.size.height * 0.4);
    _pointer = Offset(
      (away.dx / 150).clamp(-1, 1),
      (away.dy / 190).clamp(-1, 1),
    );
    // Looks around by itself again after a while.
    _forget?.cancel();
    _forget = Timer(const Duration(seconds: 4), () => _pointer = null);
    if (!_clock.isAnimating) _moveEyes();
  }

  void _moveEyes() {
    final time = _clock.value;
    double wave(int times, [double shift = 0]) =>
        sin((time * times + shift) * 2 * pi);
    final aim =
        widget.look ??
        switch (widget.mood) {
          RobotMood.thinking => Offset(0.7 * wave(3), -0.75),
          _ =>
            _pointer ??
                Offset(pow(wave(1), 3) * 0.8, 0.3 * pow(wave(2, 0.3), 3)),
        };
    if (_clock.isAnimating) {
      // Glides instead of jumping.
      _eyes += (aim - _eyes) * 0.16;
    } else {
      setState(() => _eyes = aim);
    }
  }

  /// Does one thing and then rests again. Shows its happy face without moving
  /// when the user reduces motion.
  Future<void> perform(RobotAction action) async {
    if (!mounted) return;
    setState(() => _action = action);
    final still = MediaQuery.disableAnimationsOf(context);
    _acting.duration = Duration(milliseconds: still ? 1 : action._length);
    try {
      await _acting.forward(from: 0).orCancel;
    } on TickerCanceled {
      return; // Another action took over.
    }
    if (mounted && !still) setState(() => _action = null);
  }

  void _play() {
    unawaited(HapticFeedback.lightImpact());
    unawaited(perform(RobotAction.values[_turn++ % RobotAction.values.length]));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final robot = Center(
      child: GestureDetector(
        excludeFromSemantics: widget.buttons,
        onTap: _play,
        child: RepaintBoundary(
          child: SizedBox(
            key: _picture,
            width: widget.height * _space.width / _space.height,
            height: widget.height,
            child: CustomPaint(
              painter: _RobotPainter(
                mood: widget.mood,
                action: _action,
                acting: _acting,
                clock: _clock,
                eyes: () => _eyes,
                at: _eyes,
              ),
            ),
          ),
        ),
      ),
    );
    if (!widget.buttons) return ExcludeSemantics(child: robot);
    return Column(
      children: [
        robot,
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.sm,
          children: [
            for (final action in RobotAction.values)
              ActionChip(
                label: Text(switch (action) {
                  RobotAction.wave => l10n.robotWave,
                  RobotAction.dance => l10n.robotDance,
                  RobotAction.jump => l10n.robotJump,
                  RobotAction.spin => l10n.robotSpin,
                  RobotAction.love => l10n.robotLove,
                }),
                // A mouse-sized chip would be too small for a finger.
                materialTapTargetSize: MaterialTapTargetSize.padded,
                labelStyle: context.text.titleSmall,
                backgroundColor: context.colors.surface,
                side: BorderSide(color: context.colors.controlBorder),
                onPressed: () => perform(action),
              ),
          ],
        ),
      ],
    );
  }
}

const _space = Size(260, 270);

class _RobotPainter extends CustomPainter {
  _RobotPainter({
    required this.mood,
    required this.action,
    required this.acting,
    required this.clock,
    required this.eyes,
    required this.at,
  }) : super(repaint: Listenable.merge([clock, acting]));

  final RobotMood mood;
  final RobotAction? action;
  final Animation<double> acting;
  final Animation<double> clock;
  final Offset Function() eyes;
  final Offset at;

  static Paint _fill(Color color) => Paint()..color = color;
  static Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  double _wave(int times, [double shift = 0]) =>
      sin((clock.value * times + shift) * 2 * pi);

  @override
  bool shouldRepaint(_RobotPainter old) =>
      old.mood != mood || old.action != action || old.at != at;

  void _shell(Canvas canvas, Path path, {Color color = RobotColors.shell}) {
    final box = path.getBounds();
    final low = color == RobotColors.shell
        ? RobotColors.shellShade
        : RobotColors.jointShade;
    canvas
      ..drawPath(
        path,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.55),
            radius: 1.15,
            colors: [Color.lerp(color, BookColors.onCover, 0.55)!, color, low],
            stops: const [0, 0.45, 1],
          ).createShader(box),
      )
      ..drawPath(path, _line(RobotColors.outline.withValues(alpha: 0.55), 1.3));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _space.width);
    final doing = action;
    final t = doing == null ? 0.0 : acting.value;
    // Comes and goes softly at both ends of an action.
    final on = doing == null ? 0.0 : min(1, min(t, 1 - t) * 6).toDouble();
    double beat(double times) => sin(t * times * 2 * pi) * on;

    var hop = 0.0;
    var lean = 0.02 * _wave(1);
    var tilt = 0.035 * _wave(1, 0.2) + eyes().dx * 0.06;
    var squash = 0.0;
    var turn = 1.0;
    var left = (0.5 + 0.06 * _wave(2), 0.12);
    var right = (0.5 + 0.06 * _wave(2, 0.5), 0.12);
    (double, double) to((double, double) from, double a, double b) =>
        (from.$1 + (a - from.$1) * on, from.$2 + (b - from.$2) * on);
    switch (doing) {
      case RobotAction.wave:
        right = to(right, 2.35, 0.5 + 0.55 * sin(t * 8 * pi));
        tilt += 0.1 * on;
      case RobotAction.dance:
        hop = 9 * beat(4).abs();
        lean += 0.15 * beat(2);
        tilt -= 0.2 * beat(2);
        left = to(left, 1.5 + 1.1 * sin(t * 8 * pi), 0.6);
        right = to(right, 1.5 - 1.1 * sin(t * 8 * pi), 0.6);
      case RobotAction.jump:
        final up = sin(t * 2 * pi).abs();
        hop = 30 * up * on;
        squash = 0.1 * (1 - up) * on;
        left = to(left, 2.6, 0.2);
        right = to(right, 2.6, 0.2);
      case RobotAction.spin:
        turn = cos(Curves.easeInOut.transform(t) * 4 * pi);
        hop = 14 * on;
        left = to(left, 1.4, 0);
        right = to(right, 1.4, 0);
      case RobotAction.love:
        left = to(left, 1.15, 1.7);
        right = to(right, 1.15, 1.7);
        tilt += 0.1 * sin(t * 4 * pi) * on;
      case null:
        if (mood == RobotMood.thinking) {
          right = (1.0, 1.75 + 0.08 * _wave(6));
          tilt += 0.08;
        } else if (mood == RobotMood.talking) {
          left = (0.8 + 0.25 * _wave(5), 0.5);
          right = (0.8 + 0.25 * _wave(6, 0.3), 0.5);
        } else if (mood == RobotMood.caring) {
          left = (1.15, 1.7);
          right = (1.15, 1.7);
          tilt += 0.07;
        }
    }
    final float = 4 * _wave(2);

    // The shadow shrinks as the robot rises.
    final away = (hop + float + 4) / 52;
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: const Offset(130, 259),
          width: 92 * (1 - away * 0.45),
          height: 11 * (1 - away * 0.4),
        ),
        Paint()
          ..color = RobotColors.shadow.withValues(alpha: 0.26 - away * 0.12)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..save()
      ..translate(130, 250 - hop + float)
      ..rotate(lean)
      ..scale(
        (1 + squash) * (turn.abs() < 0.06 ? 0.06 : turn.abs()),
        1 - squash,
      )
      ..translate(-130, -250);

    final back = turn < 0;
    _arm(canvas, -1, left);
    _arm(canvas, 1, right);
    _body(canvas, back);
    canvas
      ..save()
      ..translate(130, 168)
      ..rotate(tilt)
      ..translate(-130, -168);
    _head(canvas, back, t, on);
    canvas
      ..restore()
      ..restore();
    _around(canvas, t, on);
  }

  void _body(Canvas canvas, bool back) {
    _shell(
      canvas,
      Path()..addRRect(
        RRect.fromLTRBR(116, 160, 144, 184, const Radius.circular(6)),
      ),
      color: RobotColors.joint,
    );
    _shell(
      canvas,
      Path()
        ..moveTo(96, 190)
        ..quadraticBezierTo(98, 174, 130, 174)
        ..quadraticBezierTo(162, 174, 164, 190)
        ..quadraticBezierTo(170, 224, 152, 238)
        ..quadraticBezierTo(130, 250, 108, 238)
        ..quadraticBezierTo(90, 224, 96, 190)
        ..close(),
    );
    if (back) return;
    // A heart that glows with each breath.
    final glow = 0.6 + 0.4 * _wave(4);
    canvas
      ..drawCircle(
        const Offset(130, 206),
        17,
        Paint()
          ..color = RobotColors.eye.withValues(alpha: 0.28 * glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      )
      ..drawCircle(const Offset(130, 206), 12, _fill(RobotColors.visor));
    _heart(
      canvas,
      const Offset(130, 206),
      5.4,
      Color.lerp(RobotColors.eyeLow, RobotColors.eye, glow)!,
    );
  }

  void _arm(Canvas canvas, int side, (double, double) joint) {
    final (shoulder, elbow) = joint;
    Offset way(double angle) => Offset(side * sin(angle), cos(angle));
    final from = Offset(130.0 + side * 31, 193);
    final bend = from + way(shoulder) * 25;
    final end = bend + way(shoulder + elbow) * 24;
    final arm = Path()
      ..moveTo(from.dx, from.dy)
      ..lineTo(bend.dx, bend.dy)
      ..lineTo(end.dx, end.dy);
    canvas
      ..drawPath(arm, _line(RobotColors.jointShade, 11))
      ..drawPath(arm, _line(RobotColors.joint, 8.4));
    _shell(canvas, Path()..addOval(Rect.fromCircle(center: from, radius: 9)));
    final hand = end + way(shoulder + elbow) * 6;
    final thumb = hand + Offset(-side * 8.5, -5);
    _shell(canvas, Path()..addOval(Rect.fromCircle(center: thumb, radius: 5)));
    _shell(canvas, Path()..addOval(Rect.fromCircle(center: hand, radius: 11)));
  }

  void _head(Canvas canvas, bool back, double t, double on) {
    // The antenna lags behind and lights up while it thinks.
    final bend = 7 * _wave(3) + (action == null ? 0 : 9 * sin(t * 8 * pi) * on);
    final top = Offset(130 + bend, 17);
    canvas.drawPath(
      Path()
        ..moveTo(130, 50)
        ..quadraticBezierTo(130, 32, top.dx, top.dy + 6),
      _line(RobotColors.jointShade, 9),
    );
    final busy = mood == RobotMood.thinking;
    if (busy) {
      canvas.drawCircle(
        top,
        19,
        Paint()
          ..color = RobotColors.lamp.withValues(alpha: 0.35 + 0.3 * _wave(10))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    _shell(
      canvas,
      Path()..addOval(Rect.fromCenter(center: top, width: 34, height: 19)),
      color: busy ? RobotColors.lamp : RobotColors.joint,
    );
    for (final side in [-1, 1]) {
      _shell(
        canvas,
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(130.0 + side * 81, 108),
              width: 25,
              height: 46,
            ),
            const Radius.circular(12),
          ),
        ),
      );
    }
    _shell(
      canvas,
      Path()
        ..moveTo(130, 44)
        ..cubicTo(194, 44, 212, 74, 210, 112)
        ..cubicTo(208, 152, 180, 168, 130, 168)
        ..cubicTo(80, 168, 52, 152, 50, 112)
        ..cubicTo(48, 74, 66, 44, 130, 44)
        ..close(),
    );
    if (back) {
      for (final y in [96.0, 108.0, 120.0]) {
        canvas.drawLine(
          Offset(108, y),
          Offset(152, y),
          _line(RobotColors.outline.withValues(alpha: 0.5), 3),
        );
      }
      return;
    }
    final visor = RRect.fromLTRBR(66, 66, 194, 150, const Radius.circular(36));
    canvas
      ..drawRRect(
        visor,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [RobotColors.visorLight, RobotColors.visor],
            stops: [0, 0.5],
          ).createShader(visor.outerRect),
      )
      ..drawRRect(visor, _line(RobotColors.outline, 2));
    canvas
      ..save()
      ..clipRRect(visor);
    _face(canvas, t, on);
    canvas
      ..restore()
      ..drawPath(
        Path()
          ..moveTo(80, 92)
          ..quadraticBezierTo(82, 77, 99, 74),
        _line(BookColors.onCover.withValues(alpha: 0.45), 4),
      );
  }

  void _face(Canvas canvas, double t, double on) {
    final look = eyes();
    final shift = Offset(look.dx * 13, look.dy * 9);
    final happy =
        on > 0.3 && action != RobotAction.love && action != RobotAction.spin;
    final blink = clock.value * 4 % 1 > 0.965;
    final bright = _line(RobotColors.eye, 6);
    for (final side in [-1, 1]) {
      final centre = Offset(130.0 + side * 29, 102) + shift;
      // The far eye gets smaller, as if the head were round.
      final near = 1 + 0.12 * look.dx * side;
      canvas.drawCircle(
        centre,
        21,
        Paint()
          ..color =
              (action == RobotAction.love ? RobotColors.love : RobotColors.eye)
                  .withValues(alpha: 0.22)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      if (action == RobotAction.love && on > 0.3) {
        _heart(canvas, centre, 11 + 1.6 * sin(t * 12 * pi), RobotColors.love);
      } else if (happy || mood == RobotMood.caring && action == null) {
        canvas.drawArc(
          Rect.fromCenter(
            center: centre.translate(0, 5),
            width: 23,
            height: 22,
          ),
          1.1 * pi,
          0.8 * pi,
          false,
          bright,
        );
      } else if (blink) {
        canvas.drawLine(
          centre.translate(-9, 0),
          centre.translate(9, 0),
          bright..strokeWidth = 4.5,
        );
      } else {
        final eye = Rect.fromCenter(
          center: centre,
          width: 21 * near,
          height: (mood == RobotMood.thinking ? 21 : 28) * near,
        );
        canvas
          ..drawOval(
            eye,
            Paint()
              ..shader = const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [RobotColors.eye, RobotColors.eyeLow],
              ).createShader(eye),
          )
          // The glint moves further, which shows where it looks.
          ..drawOval(
            Rect.fromCenter(
              center: centre + Offset(look.dx * 3.5 - 2.5, look.dy * 5 - 4.5),
              width: 6.5,
              height: 8.5,
            ),
            _fill(BookColors.onCover.withValues(alpha: 0.92)),
          );
      }
    }
    final mouth = Offset(130, 128) + shift * 0.8;
    if (action == null && mood == RobotMood.talking) {
      final open = 3 + 7 * (_wave(22).abs() * (0.5 + 0.5 * _wave(7).abs()));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: mouth, width: 19, height: open + 3),
          const Radius.circular(7),
        ),
        _fill(RobotColors.eye),
      );
    } else if (action == null && mood == RobotMood.thinking) {
      canvas.drawLine(
        mouth.translate(-6, 1),
        mouth.translate(6, 1 + _wave(5)),
        _line(RobotColors.eye, 4),
      );
    } else if (happy) {
      canvas.drawPath(
        Path()
          ..moveTo(mouth.dx - 14, mouth.dy - 4)
          ..quadraticBezierTo(
            mouth.dx,
            mouth.dy + 18,
            mouth.dx + 14,
            mouth.dy - 4,
          )
          ..close(),
        _fill(RobotColors.eye),
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(mouth.dx - 11, mouth.dy - 2)
          ..quadraticBezierTo(
            mouth.dx,
            mouth.dy + 8,
            mouth.dx + 11,
            mouth.dy - 2,
          ),
        _line(RobotColors.eye, 4.5),
      );
    }
  }

  /// Hearts, notes and dots in the air.
  void _around(Canvas canvas, double t, double on) {
    if (action == RobotAction.love) {
      for (var i = 0; i < 6; i++) {
        final up = (t * 1.6 + i / 6) % 1;
        final side = i.isEven ? -1 : 1;
        _heart(
          canvas,
          Offset(
            130.0 + side * (88 + 12 * sin(up * 2 * pi + i)),
            190 - 160 * up,
          ),
          5 + i % 3 * 2.0,
          RobotColors.love.withValues(alpha: sin(up * pi) * on),
        );
      }
    } else if (action == RobotAction.dance) {
      for (var i = 0; i < 4; i++) {
        final up = (t * 2 + i / 4) % 1;
        final side = i.isEven ? -1 : 1;
        final at = Offset(
          130.0 + side * (98 + 8 * sin(up * 2 * pi)),
          150 - 110 * up,
        );
        final note = RobotColors.joint.withValues(alpha: sin(up * pi) * on);
        canvas
          ..drawOval(
            Rect.fromCenter(center: at, width: 11, height: 8),
            _fill(note),
          )
          ..drawLine(
            at.translate(4.6, 0),
            at.translate(4.6, -19),
            _line(note, 2.4),
          )
          ..drawLine(
            at.translate(4.6, -19),
            at.translate(12, -14),
            _line(note, 3.2),
          );
      }
    } else if (mood == RobotMood.thinking && action == null) {
      for (var i = 0; i < 3; i++) {
        final up = max(0.0, _wave(6, -i * 0.13));
        canvas.drawCircle(
          Offset(206.0 + i * 15, 34 - i * 9 - 4 * up),
          3.6 + i * 1.5,
          _fill(RobotColors.joint.withValues(alpha: 0.35 + 0.65 * up)),
        );
      }
    }
  }

  static void _heart(Canvas canvas, Offset at, double r, Color color) =>
      canvas.drawPath(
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
