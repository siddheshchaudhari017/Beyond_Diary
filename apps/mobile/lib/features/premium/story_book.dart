import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:material_ui/material_ui.dart';

enum StoryBookState { waiting, making, ready }

/// The book as it will be printed. It sways while it waits, lies open and
/// turns its pages while the file is made, and closes when it is ready.
class StoryBook extends StatefulWidget {
  const StoryBook({
    required this.title,
    required this.author,
    required this.months,
    required this.avatar,
    required this.state,
    super.key,
  });

  final String title;
  final String author;
  final String months;

  /// Who sits on the cover.
  final Avatar avatar;
  final StoryBookState state;

  @override
  State<StoryBook> createState() => _StoryBookState();
}

class _StoryBookState extends State<StoryBook> with TickerProviderStateMixin {
  static const _leaves = 3;

  late final _sway = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );

  /// 0 is closed, 1 is open.
  late final _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final _pages = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2700),
  );

  /// The finished cover turns to the reader and shines once.
  late final _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  bool get _making => widget.state == StoryBookState.making;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(StoryBook old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) _run();
  }

  void _run() {
    final alive = AppMotion.alive(context);
    final still = MediaQuery.disableAnimationsOf(context);
    _loop(_sway, alive);
    _loop(_pages, alive && _making);
    _move(_open, _making, still);
    _move(_reveal, widget.state == StoryBookState.ready, still);
  }

  void _loop(AnimationController clock, bool on) {
    if (on && !clock.isAnimating) clock.repeat();
    if (!on) clock.stop();
  }

  void _move(AnimationController clock, bool forward, bool still) {
    if (still) {
      clock.value = forward ? 1 : 0;
    } else {
      forward ? clock.forward() : clock.reverse();
    }
  }

  @override
  void dispose() {
    for (final clock in [_sway, _open, _pages, _reveal]) {
      clock.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Words on a picture of a book keep their place, whatever the text size.
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: SizedBox(
          height: 280,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (_, box) {
              const ratio = BookCover.width / BookCover.height;
              // Two pages have to fit beside each other.
              final width = min(230 * ratio, box.maxWidth / 2);
              final size = Size(width, width / ratio);
              final cover = RepaintBoundary(
                child: BookCover(
                  title: widget.title,
                  author: widget.author,
                  months: widget.months,
                  avatar: widget.avatar,
                ),
              );
              return AnimatedBuilder(
                animation: Listenable.merge([_sway, _open, _pages, _reveal]),
                builder: (_, _) => _book(size, cover),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _book(Size size, Widget cover) {
    final open = Curves.easeInOutCubic.transform(_open.value);
    final reveal = Curves.easeOutBack.transform(_reveal.value);
    final wave = sin(_sway.value * 2 * pi);
    final turned =
        (0.44 + 0.14 * wave) * (1 - open) * (1 - reveal) + 0.05 * wave;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _DustPainter(_sway, strength: 0.35 + 0.65 * open),
          ),
        ),
        Positioned(
          bottom: 4,
          child: _Shadow(width: size.width * (1.05 + 0.9 * open)),
        ),
        Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0011)
            ..translateByDouble(
              size.width / 2 * open,
              -4 + 4 * cos(_sway.value * 4 * pi),
              0,
              1,
            )
            ..rotateX(-0.28 * open)
            ..rotateY(turned)
            ..scaleByDouble(1 + 0.06 * reveal, 1 + 0.06 * reveal, 1, 1),
          child: SizedBox.fromSize(
            size: size,
            child: Stack(
              clipBehavior: Clip.none,
              children: _parts(size, cover, open),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _parts(Size size, Widget cover, double open) {
    final front = Positioned.fill(
      child: _Turned(
        angle: open * 0.97 * pi,
        front: Stack(
          fit: StackFit.expand,
          children: [
            cover,
            CustomPaint(painter: _ShinePainter(_reveal)),
          ],
        ),
        back: const _Board(lined: true),
      ),
    );
    final leaves = [
      for (var i = 0; i < _leaves; i++) (_pages.value + i / _leaves) % 1,
    ];
    // The leaf that stands up hides the ones that lie flat.
    leaves.sort((a, b) => (b - 0.5).abs().compareTo((a - 0.5).abs()));
    final coverIsLeft = open > 0.5;
    return [
      // The thickness of the book, seen from the side when it is turned.
      for (var i = 6; i >= 0; i--)
        Positioned.fill(
          child: Transform(
            transform: Matrix4.translationValues(0, 0, i * 3.2 + 2),
            child: i == 6 ? const _Board() : const _PaperEdge(),
          ),
        ),
      if (coverIsLeft) front,
      const Positioned.fill(child: _Paper()),
      if (_making && open > 0.9)
        for (final leaf in leaves)
          Positioned.fill(
            child: _Turned(
              angle: Curves.easeInOut.transform(leaf) * 0.96 * pi,
              front: const _Paper(),
              back: const _Paper(mirrored: true),
            ),
          ),
      if (!coverIsLeft) front,
    ];
  }
}

/// Something flat that turns around its left edge, with two sides.
class _Turned extends StatelessWidget {
  const _Turned({required this.angle, required this.front, required this.back});

  final double angle;
  final Widget front;
  final Widget back;

  @override
  Widget build(BuildContext context) => Transform(
    alignment: Alignment.centerLeft,
    transform: Matrix4.rotationY(angle),
    child: angle < pi / 2 ? front : Transform.flip(flipX: true, child: back),
  );
}

const _edges = BorderRadius.horizontal(
  left: Radius.circular(3),
  right: Radius.circular(7),
);

class _Board extends StatelessWidget {
  const _Board({this.lined = false});

  /// Paper is glued to the inside of a cover.
  final bool lined;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: BookColors.board,
      borderRadius: _edges,
    ),
    child: lined
        ? const Padding(padding: EdgeInsets.all(4), child: _Paper(blank: true))
        : null,
  );
}

/// One of the sheets that only show their edge.
class _PaperEdge extends StatelessWidget {
  const _PaperEdge();

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(0, 3, 2, 3),
    decoration: BoxDecoration(
      color: BookColors.paper,
      borderRadius: _edges,
      border: Border.all(color: BookColors.paperEdge, width: 0.8),
    ),
  );
}

class _Paper extends StatelessWidget {
  const _Paper({this.blank = false, this.mirrored = false});

  final bool blank;
  final bool mirrored;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _PaperPainter(blank: blank, mirrored: mirrored),
      size: Size.infinite,
    ),
  );
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter({required this.blank, required this.mirrored});

  final bool blank;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final page = Rect.fromLTRB(0, 3, size.width - 2, size.height - 3);
    final shape = RRect.fromRectAndRadius(page, const Radius.circular(3));
    canvas
      ..drawRRect(shape, Paint()..color = BookColors.paper)
      ..drawRRect(
        shape,
        Paint()
          ..color = BookColors.paperEdge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
    if (!blank) {
      final line = Paint()
        ..color = BookColors.print
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      // The back of a leaf is turned over as a whole, so its lines start at
      // the other side.
      final left = page.width * (mirrored ? 0.86 : 0.14);
      final right = page.width * (mirrored ? 0.14 : 0.86);
      const ends = [1.0, 0.96, 0.99, 0.6, 0.97, 1.0, 0.94, 0.98, 0.45];
      for (final (i, end) in ends.indexed) {
        final y = page.height * (0.22 + 0.072 * i);
        canvas.drawLine(
          Offset(left, y),
          Offset(left + (right - left) * end, y),
          line,
        );
      }
      canvas.drawLine(
        Offset(page.width * 0.34, page.height * 0.12),
        Offset(page.width * 0.66, page.height * 0.12),
        Paint()
          ..color = BookColors.deepGold
          ..strokeWidth = 3.4
          ..strokeCap = StrokeCap.round,
      );
    }
    // Darker towards the middle of the book.
    final fold = Rect.fromLTRB(0, page.top, page.width * 0.24, page.bottom);
    canvas.drawRect(
      fold,
      Paint()
        ..shader = LinearGradient(
          colors: [
            BookColors.shade.withValues(alpha: 0.2),
            BookColors.shade.withValues(alpha: 0),
          ],
        ).createShader(fold),
    );
  }

  @override
  bool shouldRepaint(_PaperPainter old) =>
      old.blank != blank || old.mirrored != mirrored;
}

/// The cover of the PDF, drawn from the same picture and the same words.
class BookCover extends StatelessWidget {
  const BookCover({
    required this.title,
    required this.author,
    required this.months,
    required this.avatar,
    this.alive = false,
    super.key,
  });

  /// An A5 page. Everything on the cover is measured in its points.
  static const width = 420.0;
  static const height = 595.0;

  /// Where the author sits. The server prints the character at this place.
  static const _person = 112.0;
  static const _ground = 525.0;

  static const edges = _edges;
  static final shadow = BookColors.shade.withValues(alpha: 0.35);

  @visibleForTesting
  static const art = AssetImage('assets/art/pdf_cover.jpg');

  final String title;
  final String author;
  final String months;
  final Avatar avatar;

  /// Breathes and looks around instead of sitting still.
  final bool alive;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: _edges,
    child: FittedBox(
      fit: BoxFit.fill,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Seen until the picture has loaded.
            const ColoredBox(color: BookColors.board),
            Image(
              image: art,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, _, _) => const SizedBox(),
            ),
            Positioned(
              bottom: height - _ground,
              left: (width - _person) / 2,
              width: _person,
              child: alive
                  ? AvatarView(
                      avatar,
                      action: AvatarAction.read,
                      seated: true,
                      part: seatedPart(avatar),
                    )
                  : AspectRatio(
                      aspectRatio: seatedPart(avatar).size.aspectRatio,
                      child: AvatarPicture(
                        avatar,
                        part: seatedPart(avatar),
                        pose: readingPose,
                      ),
                    ),
            ),
            const CustomPaint(painter: _FoldPainter()),
            Positioned(
              top: 62,
              left: 72,
              right: 72,
              child: Column(
                children: [
                  _gold(title, 46, lines: 3),
                  const SizedBox(height: 10),
                  const SizedBox(
                    width: 124,
                    height: 10,
                    child: CustomPaint(painter: _OrnamentPainter()),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    months,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Figtree',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: BookColors.onCover,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 36,
              left: 60,
              right: 60,
              child: _gold(author, author.length > 22 ? 16 : 21),
            ),
          ],
        ),
      ),
    ),
  );

  static Widget _gold(String text, double size, {int lines = 1}) => Text(
    text,
    maxLines: lines,
    overflow: TextOverflow.ellipsis,
    textAlign: TextAlign.center,
    style: TextStyle(
      fontFamily: 'Storybook',
      fontSize: size,
      height: 1.25,
      fontWeight: FontWeight.w700,
      color: BookColors.foil,
    ),
  );
}

void _diamond(Canvas canvas, Offset at, double size, Paint paint) {
  canvas.drawPath(
    Path()
      ..moveTo(at.dx, at.dy - size)
      ..lineTo(at.dx + size, at.dy)
      ..lineTo(at.dx, at.dy + size)
      ..lineTo(at.dx - size, at.dy)
      ..close(),
    paint,
  );
}

/// The fold that a cover has beside its spine.
class _FoldPainter extends CustomPainter {
  const _FoldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final fold = Rect.fromLTWH(0, 0, 30, size.height);
    canvas.drawRect(
      fold,
      Paint()
        ..shader = LinearGradient(
          colors: [
            BookColors.spine.withValues(alpha: 0.75),
            BookColors.onCover.withValues(alpha: 0.16),
            BookColors.spine.withValues(alpha: 0.35),
            BookColors.spine.withValues(alpha: 0),
          ],
          stops: const [0, 0.38, 0.5, 1],
        ).createShader(fold),
    );
  }

  @override
  bool shouldRepaint(_FoldPainter old) => false;
}

class _OrnamentPainter extends CustomPainter {
  const _OrnamentPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..color = BookColors.gold
      ..strokeWidth = 1.2;
    final middle = size.center(Offset.zero);
    for (final side in [-1, 1]) {
      canvas.drawLine(
        middle + Offset(side * 10, 0),
        middle + Offset(side * size.width / 2, 0),
        gold,
      );
    }
    _diamond(canvas, middle, 4.5, gold);
  }

  @override
  bool shouldRepaint(_OrnamentPainter old) => false;
}

/// Light that runs over the finished cover once.
class _ShinePainter extends CustomPainter {
  _ShinePainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final way = (progress.value - 0.45) / 0.55;
    if (way <= 0 || way >= 1) return;
    final light = Rect.fromCenter(
      center: Offset.zero,
      width: 60,
      height: size.height * 2,
    );
    canvas
      ..clipRRect(_edges.toRRect(Offset.zero & size))
      ..translate((size.width + 160) * way - 80, size.height / 2)
      ..rotate(0.4)
      ..drawRect(
        light,
        Paint()
          ..shader = LinearGradient(
            colors: [
              PremiumColors.shine.withValues(alpha: 0),
              PremiumColors.shine.withValues(alpha: 0.7),
              PremiumColors.shine.withValues(alpha: 0),
            ],
          ).createShader(light),
      );
  }

  @override
  bool shouldRepaint(_ShinePainter old) => old.progress != progress;
}

class _Shadow extends StatelessWidget {
  const _Shadow({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: AppRadii.pill,
      boxShadow: [
        BoxShadow(
          color: BookColors.shade.withValues(alpha: 0.34),
          blurRadius: 14,
        ),
      ],
    ),
    child: SizedBox(width: width, height: 5),
  );
}

/// Bright specks that rise around the book, more of them while it is open.
class _DustPainter extends CustomPainter {
  _DustPainter(this.clock, {required this.strength}) : super(repaint: clock);

  static const _count = 26;

  final Animation<double> clock;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var i = 0; i < _count; i++) {
      // Whole rounds, so that the end of the loop meets its start.
      final time = (clock.value * (1 + i % 2) + i * 0.618) % 1;
      final side = (i * 0.755) % 1;
      paint.color = BookColors.dust.withValues(
        alpha: sin(time * pi) * strength,
      );
      canvas.drawCircle(
        Offset(
          size.width * side + 8 * sin(time * 2 * pi + i),
          size.height * (1 - time),
        ),
        1.2 + (i % 4) * 0.7,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DustPainter old) => old.strength != strength;
}
