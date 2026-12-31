import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:flutter/widgets.dart';

/// The smiling microphone of board 1, screen 5. It is drawn, not a picture, so
/// it stays sharp and can move with the voice.
class MicBuddy extends StatefulWidget {
  const MicBuddy({required this.level, this.asleep = false, super.key});

  /// Loudness from 0 to 1.
  final double level;

  /// Eyes closed, while paused.
  final bool asleep;

  @override
  State<MicBuddy> createState() => _MicBuddyState();
}

class _MicBuddyState extends State<MicBuddy>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(MicBuddy oldWidget) {
    super.didUpdateWidget(oldWidget);
    _run();
  }

  void _run() {
    if (widget.asleep || MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(end: widget.asleep ? 0.0 : widget.level),
    duration: const Duration(milliseconds: 120),
    builder: (_, level, _) => AspectRatio(
      aspectRatio: 160 / 230,
      child: CustomPaint(painter: _MicPainter(_clock, level, widget.asleep)),
    ),
  );
}

class _MicPainter extends CustomPainter {
  _MicPainter(this.clock, this.level, this.asleep) : super(repaint: clock);

  final Animation<double> clock;
  final double level;
  final bool asleep;

  static const _c = MicColors();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 160);
    final sway = sin(clock.value * 2 * pi) * 0.02 * (asleep ? 0 : 1);
    canvas
      ..translate(80, 215)
      ..rotate(sway)
      ..translate(-80, -215);

    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    Paint fill(Color color) => Paint()..color = color;

    // Stand: a U around the head, a neck and a round foot.
    canvas
      ..drawArc(
        const Rect.fromLTRB(20, 60, 140, 186),
        0.12 * pi,
        0.76 * pi,
        false,
        line(_c.outline, 11),
      )
      ..drawArc(
        const Rect.fromLTRB(20, 60, 140, 186),
        0.12 * pi,
        0.76 * pi,
        false,
        line(_c.metal, 6),
      )
      ..drawRRect(
        RRect.fromLTRBR(72, 184, 88, 208, const Radius.circular(4)),
        fill(_c.outline),
      )
      ..drawRRect(
        RRect.fromLTRBR(42, 204, 118, 224, const Radius.circular(10)),
        fill(_c.outline),
      )
      ..drawRRect(
        RRect.fromLTRBR(48, 207, 112, 214, const Radius.circular(4)),
        fill(_c.metal),
      );

    // Head.
    final head = RRect.fromLTRBR(35, 24, 125, 168, const Radius.circular(45));
    canvas
      ..drawRRect(head, fill(_c.outline))
      ..drawRRect(
        head.deflate(4),
        Paint()
          ..shader = LinearGradient(
            colors: [_c.light, _c.body, _c.shade],
            stops: const [0, 0.55, 1],
          ).createShader(head.outerRect),
      );

    // Grille.
    canvas
      ..save()
      ..clipRRect(head.deflate(5));
    for (var i = 0; i < 4; i++) {
      final y = 42.0 + i * 11;
      canvas.drawLine(Offset(30, y), Offset(130, y), line(_c.shade, 3));
    }
    canvas
      ..drawRect(const Rect.fromLTRB(30, 84, 130, 90), fill(_c.outline))
      ..restore();

    // Headphones.
    canvas
      ..drawArc(
        const Rect.fromLTRB(22, 6, 138, 150),
        1.08 * pi,
        0.84 * pi,
        false,
        line(_c.outline, 11),
      )
      ..drawArc(
        const Rect.fromLTRB(22, 6, 138, 150),
        1.12 * pi,
        0.76 * pi,
        false,
        line(_c.phones, 5),
      );
    for (final left in [14.0, 122.0]) {
      final cup = RRect.fromLTRBR(
        left,
        58,
        left + 24,
        108,
        const Radius.circular(12),
      );
      canvas
        ..drawRRect(cup, fill(_c.outline))
        ..drawRRect(cup.deflate(4), fill(_c.phones));
    }

    // Face.
    final blink = asleep || (clock.value * 4 % 2) > 1.93;
    for (final x in [62.0, 98.0]) {
      if (blink) {
        canvas.drawArc(
          Rect.fromCenter(center: Offset(x, 113), width: 14, height: 8),
          0,
          pi,
          false,
          line(_c.ink, 3),
        );
      } else {
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset(x, 113), width: 13, height: 17),
            fill(_c.ink),
          )
          ..drawCircle(Offset(x + 2, 109), 3, fill(_c.shine));
      }
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(80 + (x - 80) * 1.6, 127),
          width: 13,
          height: 8,
        ),
        fill(_c.cheek),
      );
    }
    if (level > 0.12 && !asleep) {
      canvas
        ..save()
        ..clipRect(const Rect.fromLTRB(40, 124, 120, 170))
        ..drawOval(
          Rect.fromCenter(
            center: const Offset(80, 125),
            width: 22,
            height: 12 + 24 * level,
          ),
          fill(_c.mouth),
        )
        ..restore();
    } else {
      canvas.drawArc(
        const Rect.fromLTRB(70, 116, 90, 134),
        0.15 * pi,
        0.7 * pi,
        false,
        line(_c.ink, 3),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MicPainter old) =>
      old.level != level || old.asleep != asleep;
}
