import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Content that rises into place when it first appears. [order] makes a list
/// arrive one after the other. Still when the user reduces motion.
class AppEntrance extends StatefulWidget {
  const AppEntrance({required this.child, this.order = 0, super.key});

  final Widget child;
  final int order;

  @override
  State<AppEntrance> createState() => _AppEntranceState();
}

class _AppEntranceState extends State<AppEntrance>
    with SingleTickerProviderStateMixin {
  static const _step = 60;
  static const _length = 320;
  late final int _wait = min(widget.order, 6) * _step;
  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _wait + _length),
  );
  late final _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(_wait / (_wait + _length), 1, curve: Curves.easeOutCubic),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isCompleted) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _progress,
    child: AnimatedBuilder(
      animation: _progress,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, 18 * (1 - _progress.value)),
        child: child,
      ),
      child: widget.child,
    ),
  );
}

/// Becomes slightly smaller while touched, so a press is felt at once.
class PressScale extends StatelessWidget {
  const PressScale({required this.pressed, required this.child, super.key});

  final bool pressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: pressed && !MediaQuery.disableAnimationsOf(context) ? 0.97 : 1,
    duration: AppMotion.quick(context),
    curve: Curves.easeOut,
    child: child,
  );
}

/// Floats gently up and down. For pictures shown while waiting.
class Floating extends StatefulWidget {
  const Floating({required this.child, super.key});

  final Widget child;

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (_, child) => Transform.translate(
      offset: Offset(0, 8 * Curves.easeInOut.transform(_controller.value) - 4),
      child: child,
    ),
    child: widget.child,
  );
}

/// One burst of falling paper behind good news. Draws nothing when the user
/// reduces motion.
class Confetti extends StatefulWidget {
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  final _pieces = [for (var i = 0; i < 70; i++) _Piece(Random(i))];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) &&
        _controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(_controller, _pieces, context.colors),
        ),
      ),
    ),
  );
}

class _Piece {
  _Piece(Random random)
    : x = random.nextDouble(),
      drift = random.nextDouble() * 0.3 - 0.15,
      delay = random.nextDouble() * 0.25,
      speed = 0.8 + random.nextDouble() * 0.5,
      turns = random.nextDouble() * 6 - 3,
      size = 6 + random.nextDouble() * 6,
      color = random.nextInt(5),
      round = random.nextInt(3) == 0;

  final double x;
  final double drift;
  final double delay;
  final double speed;
  final double turns;
  final double size;
  final int color;
  final bool round;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress, this.pieces, this.colors)
    : super(repaint: progress);

  final Animation<double> progress;
  final List<_Piece> pieces;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress.value == 0 || progress.value == 1) return;
    final palette = [
      colors.brand,
      AppColors.gold,
      colors.success,
      colors.streak,
      colors.rail,
    ];
    for (final piece in pieces) {
      final time = (progress.value - piece.delay) / (1 - piece.delay);
      if (time <= 0) continue;
      final paint = Paint()
        ..color = palette[piece.color].withValues(
          alpha: (1 - (time - 0.7) / 0.3).clamp(0, 1),
        );
      canvas
        ..save()
        ..translate(
          (piece.x + piece.drift * time) * size.width,
          (time * piece.speed * 1.1 - 0.08) * size.height,
        )
        ..rotate(piece.turns * pi * time);
      final box = Rect.fromCenter(
        center: Offset.zero,
        width: piece.size,
        height: piece.round ? piece.size : piece.size * 0.55,
      );
      piece.round ? canvas.drawOval(box, paint) : canvas.drawRect(box, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => false;
}
