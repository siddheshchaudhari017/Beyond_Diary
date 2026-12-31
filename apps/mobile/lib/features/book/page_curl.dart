import 'dart:math';
import 'dart:ui' as ui;

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Turns paper pages. The corner follows the finger, bends the page over and
/// shows its back, like a real book.
///
/// The geometry is a fold: the corner `C` was moved to the finger `P`, so the
/// paper folds along the line halfway between them.
class PageCurl extends StatefulWidget {
  const PageCurl({
    required this.page,
    required this.next,
    required this.previous,
    required this.onTurn,
    required this.paper,
    this.onMiddleTap,
    super.key,
  });

  final Widget page;

  /// Null at the end and at the start of the book.
  final Widget? next;
  final Widget? previous;

  /// Called when a turn is complete. True means forward.
  final ValueChanged<bool> onTurn;
  final VoidCallback? onMiddleTap;
  final Color paper;

  @override
  State<PageCurl> createState() => PageCurlState();
}

class PageCurlState extends State<PageCurl>
    with SingleTickerProviderStateMixin {
  static const _length = Duration(milliseconds: 520);

  late final _controller = AnimationController(vsync: this);
  Size _size = Size.zero;

  /// Null while the book lies still.
  bool? _forward;

  /// Where the corner is now, and where it belongs.
  final _corner = ValueNotifier(Offset.zero);
  double _home = 0;
  Offset _start = Offset.zero;
  late Offset _from;
  late Offset _to;
  double _lift = 0;

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(() {
        final t = Curves.easeInOut.transform(_controller.value);
        _corner.value =
            Offset.lerp(_from, _to, t)! + Offset(0, _lift * sin(pi * t));
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _settle();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    _corner.dispose();
    super.dispose();
  }

  bool _can(bool forward) => (forward ? widget.next : widget.previous) != null;

  /// Turns without a finger: a tap, a key or a button.
  void turn({required bool forward}) {
    if (_forward != null || !_can(forward)) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      widget.onTurn(forward);
      return;
    }
    _begin(forward, _size.height);
    _lift = -_size.height * 0.16;
    _run(turned: true);
  }

  void _begin(bool forward, double home) {
    _home = home;
    _corner.value = Offset(forward ? _size.width : -_size.width, home);
    setState(() => _forward = forward);
  }

  void _run({required bool turned}) {
    // The corner lies on the left when the front page is turned over.
    final left = _forward! == turned;
    _from = _corner.value;
    _to = Offset(left ? -_size.width : _size.width, _home);
    final part = (_to - _from).distance / (2 * _size.width);
    _controller
      ..duration = _length * part.clamp(0.35, 1)
      ..forward(from: 0);
  }

  void _settle() {
    final forward = _forward;
    if (forward == null) return;
    final onLeft = _corner.value.dx < 0;
    _lift = 0;
    setState(() => _forward = null);
    if (onLeft == forward) widget.onTurn(forward);
  }

  void _dragStart(DragStartDetails details) => _start = details.localPosition;

  void _dragUpdate(DragUpdateDetails details) {
    if (_controller.isAnimating) return;
    final moved = details.localPosition - _start;
    if (_forward == null) {
      if (moved.dx == 0 || !_can(moved.dx < 0)) return;
      if (MediaQuery.disableAnimationsOf(context)) return;
      _begin(moved.dx < 0, _start.dy > _size.height / 2 ? _size.height : 0);
    }
    final edge = Offset(_forward! ? _size.width : -_size.width, _home);
    _corner.value = _reachable(edge + Offset(moved.dx * 1.6, moved.dy));
  }

  /// Paper cannot stretch: the corner stays within reach of the spine.
  Offset _reachable(Offset point) {
    var p = Offset(point.dx.clamp(-_size.width, _size.width), point.dy);
    for (final (spine, reach) in [
      (Offset(0, _home), _size.width),
      (
        Offset(0, _size.height - _home),
        sqrt(_size.width * _size.width + _size.height * _size.height),
      ),
    ]) {
      final arm = p - spine;
      if (arm.distance > reach) p = spine + arm / arm.distance * reach;
    }
    return p;
  }

  void _dragEnd(DragEndDetails details) {
    final speed = details.velocity.pixelsPerSecond.dx;
    final forward = _forward;
    if (forward == null) {
      // Reduced motion: the swipe still turns the page, without the curl.
      if (speed.abs() > 200 && !_controller.isAnimating) {
        turn(forward: speed < 0);
      }
      return;
    }
    if (_controller.isAnimating) return;
    final flung = speed.abs() > 300;
    final x = _corner.value.dx;
    _run(
      turned: flung
          ? (speed < 0) == forward
          : forward
          ? x < _size.width * 0.35
          : x > -_size.width * 0.35,
    );
  }

  void _tap(TapUpDetails details) {
    final part = details.localPosition.dx / _size.width;
    if (part < 0.28 && _can(false)) {
      turn(forward: false);
    } else if (part > 0.72 && _can(true)) {
      turn(forward: true);
    } else {
      widget.onMiddleTap?.call();
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, space) {
      _size = space.biggest;
      final forward = _forward;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: _tap,
        onHorizontalDragStart: _dragStart,
        onHorizontalDragUpdate: _dragUpdate,
        onHorizontalDragEnd: _dragEnd,
        onHorizontalDragCancel: () {
          if (_forward != null && !_controller.isAnimating) _run(turned: false);
        },
        child: forward == null
            ? RepaintBoundary(child: widget.page)
            : ExcludeSemantics(
                child: IgnorePointer(
                  child: _Turning(
                    front: RepaintBoundary(
                      child: forward ? widget.page : widget.previous!,
                    ),
                    under: RepaintBoundary(
                      child: forward ? widget.next! : widget.page,
                    ),
                    corner: _corner,
                    home: _home,
                    size: _size,
                    paper: widget.paper,
                  ),
                ),
              ),
      );
    },
  );
}

class _Turning extends StatelessWidget {
  const _Turning({
    required this.front,
    required this.under,
    required this.corner,
    required this.home,
    required this.size,
    required this.paper,
  });

  final Widget front;
  final Widget under;
  final ValueNotifier<Offset> corner;
  final double home;
  final Size size;
  final Color paper;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: ValueListenableBuilder(
      valueListenable: corner,
      builder: (context, point, _) {
        final fold = PageFold(size, Offset(size.width, home), point);
        return Stack(
          fit: StackFit.expand,
          children: [
            under,
            if (fold.flat)
              front
            else ...[
              CustomPaint(painter: _RevealedShadow(fold)),
              ClipPath(clipper: _Shape(fold.lying), child: front),
              CustomPaint(painter: _FlapShadow(fold)),
              Transform(
                transform: fold.mirror,
                child: ClipPath(
                  clipper: _Shape(fold.lifted),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(color: Color.lerp(paper, _shade, 0.05)!),
                      // Print shines through thin paper a little.
                      Opacity(opacity: 0.07, child: front),
                    ],
                  ),
                ),
              ),
              CustomPaint(painter: _FlapLight(fold)),
            ],
          ],
        );
      },
    ),
  );
}

const _shade = AppColors.pageShade;

/// Where the paper folds when the corner [home] is moved to [point].
class PageFold {
  PageFold(Size size, Offset home, Offset point)
    : flat = (home - point).distance < 1,
      middle = (home + point) / 2,
      normal = (home - point).distance < 1
          ? const Offset(1, 0)
          : (home - point) / (home - point).distance,
      reach = (home - point).distance / 2 {
    final page = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(size.width, size.height),
      Offset(0, size.height),
    ];
    lying = _cut(page, keepLifted: false);
    lifted = _cut(page, keepLifted: true);
    flap = [for (final corner in lifted) reflect(corner)];
  }

  /// The corner is at home, so there is no fold.
  final bool flat;

  /// A point on the fold, and the direction from the fold to the corner.
  final Offset middle;
  final Offset normal;

  /// From the fold to the corner.
  final double reach;

  /// The part that still lies flat, the part that was lifted, and where the
  /// lifted part is now.
  late final List<Offset> lying;
  late final List<Offset> lifted;
  late final List<Offset> flap;

  double _side(Offset p) =>
      (p.dx - middle.dx) * normal.dx + (p.dy - middle.dy) * normal.dy;

  Offset reflect(Offset p) => p - normal * (2 * _side(p));

  List<Offset> _cut(List<Offset> shape, {required bool keepLifted}) {
    final sign = keepLifted ? 1.0 : -1.0;
    final result = <Offset>[];
    for (var i = 0; i < shape.length; i++) {
      final a = shape[i];
      final b = shape[(i + 1) % shape.length];
      final (da, db) = (_side(a) * sign, _side(b) * sign);
      if (da >= 0) result.add(a);
      if ((da > 0 && db < 0) || (da < 0 && db > 0)) {
        result.add(Offset.lerp(a, b, da / (da - db))!);
      }
    }
    return result;
  }

  Matrix4 get mirror {
    final Offset(dx: x, dy: y) = normal;
    final shift = 2 * (middle.dx * x + middle.dy * y);
    return Matrix4(
      1 - 2 * x * x,
      -2 * x * y,
      0,
      0, //
      -2 * x * y,
      1 - 2 * y * y,
      0,
      0, //
      0,
      0,
      1,
      0, //
      shift * x,
      shift * y,
      0,
      1,
    );
  }
}

Path _path(List<Offset> shape) => Path()..addPolygon(shape, true);

class _Shape extends CustomClipper<Path> {
  const _Shape(this.shape);

  final List<Offset> shape;

  @override
  Path getClip(Size size) => _path(shape);

  @override
  bool shouldReclip(_Shape old) => old.shape != shape;
}

/// The bent page darkens the page below it, next to the fold.
class _RevealedShadow extends CustomPainter {
  const _RevealedShadow(this.fold);

  final PageFold fold;

  @override
  void paint(Canvas canvas, Size size) {
    final width = min(fold.reach, 48.0);
    canvas.drawPath(
      _path(fold.lifted),
      Paint()
        ..shader = ui.Gradient.linear(
          fold.middle,
          fold.middle + fold.normal * max(width, 1),
          [_shade.withValues(alpha: 0.32), _shade.withValues(alpha: 0)],
        ),
    );
  }

  @override
  bool shouldRepaint(_RevealedShadow old) => old.fold != fold;
}

class _FlapShadow extends CustomPainter {
  const _FlapShadow(this.fold);

  final PageFold fold;

  @override
  void paint(Canvas canvas, Size size) {
    final height = min(fold.reach / 6, 14.0);
    canvas.drawPath(
      _path(fold.flap),
      Paint()
        ..color = _shade.withValues(alpha: 0.3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, height),
    );
  }

  @override
  bool shouldRepaint(_FlapShadow old) => old.fold != fold;
}

/// Light on the round bend: dark at the fold, bright where it turns up.
class _FlapLight extends CustomPainter {
  const _FlapLight(this.fold);

  final PageFold fold;

  @override
  void paint(Canvas canvas, Size size) {
    if (fold.reach < 1) return;
    canvas.drawPath(
      _path(fold.flap),
      Paint()
        ..shader = ui.Gradient.linear(
          fold.middle,
          fold.middle - fold.normal * fold.reach,
          [
            _shade.withValues(alpha: 0.3),
            _shade.withValues(alpha: 0.06),
            AppColors.pageLight.withValues(alpha: 0.35),
            _shade.withValues(alpha: 0.02),
            _shade.withValues(alpha: 0.1),
          ],
          [0, 0.12, 0.3, 0.6, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_FlapLight old) => old.fold != fold;
}
