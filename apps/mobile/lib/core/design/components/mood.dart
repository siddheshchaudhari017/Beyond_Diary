import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The four moods in the board's calendar legend, best first.
enum Mood {
  great(AppIcons.moodGreat),
  good(AppIcons.moodGood),
  okay(AppIcons.moodOkay),
  notGood(AppIcons.moodNotGood);

  const Mood(this.icon);

  final IconData icon;

  String label(AppLocalizations l10n) => switch (this) {
    great => l10n.moodGreat,
    good => l10n.moodGood,
    okay => l10n.moodOkay,
    notGood => l10n.moodNotGood,
  };

  Color color(AppColors c) => switch (this) {
    great => c.success,
    good => c.brandText,
    okay => c.highlight,
    notGood => c.error,
  };
}

/// A face, so a mood never depends on colour alone.
class MoodIcon extends StatelessWidget {
  const MoodIcon(this.mood, {this.size = AppSizes.icon, super.key});

  final Mood mood;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: mood.label(AppLocalizations.of(context)),
    child: CustomPaint(
      size: Size.square(size),
      painter: _FacePainter(
        mood,
        mood.color(context.colors),
        context.colors.surface,
      ),
    ),
  );
}

class _FacePainter extends CustomPainter {
  const _FacePainter(this.mood, this.color, this.ink);

  final Mood mood;
  final Color color;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 24)
      ..drawCircle(const Offset(12, 12), 11, Paint()..color = color);
    final fill = Paint()..color = ink;
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(const Offset(8.2, 9.4), 1.5, fill)
      ..drawCircle(const Offset(15.8, 9.4), 1.5, fill);
    switch (mood) {
      case Mood.great:
        canvas.drawPath(
          Path()
            ..moveTo(6.6, 13)
            ..lineTo(17.4, 13)
            ..arcToPoint(
              const Offset(6.6, 13),
              radius: const Radius.circular(5.4),
            )
            ..close(),
          fill,
        );
      case Mood.good:
        canvas.drawArc(
          const Rect.fromLTRB(7, 8.5, 17, 17.5),
          0.15 * pi,
          0.7 * pi,
          false,
          line,
        );
      case Mood.okay:
        canvas.drawLine(const Offset(8, 15.5), const Offset(16, 15.5), line);
      case Mood.notGood:
        canvas.drawArc(
          const Rect.fromLTRB(7.5, 14, 16.5, 22),
          1.18 * pi,
          0.64 * pi,
          false,
          line,
        );
    }
  }

  @override
  bool shouldRepaint(_FacePainter old) =>
      old.mood != mood || old.color != color || old.ink != ink;
}
