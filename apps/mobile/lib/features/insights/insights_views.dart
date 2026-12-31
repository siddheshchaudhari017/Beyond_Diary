import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/app_select.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/core/design/components/night_scope.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Board screen 10. Drawn only; connected in Sprint 12.
class InsightsView extends StatelessWidget {
  const InsightsView({
    required this.periods,
    required this.period,
    required this.onPeriod,
    required this.facts,
    required this.insight,
    super.key,
  });

  final List<String> periods;
  final String period;
  final ValueChanged<String> onPeriod;
  final List<({IconData icon, String name, String value, int? percent})> facts;
  final String insight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.insightsTitle,
      children: [
        _PeriodSelect(periods, period, onPeriod),
        const SizedBox(height: AppSpacing.md),
        for (final fact in facts)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: IconCard(
              icon: fact.icon,
              title: fact.name,
              body: fact.value,
              trailing: fact.percent == null
                  ? null
                  : AppProgressRing(percent: fact.percent!),
            ),
          ),
        _Note(
          title: l10n.insightsAi,
          text: insight,
          art: AppArt.robot,
          color: context.colors.levelSurface,
        ),
      ],
    );
  }
}

/// Board screen 15. Drawn only; connected in Sprint 12.
class MoodView extends StatelessWidget {
  const MoodView({
    required this.periods,
    required this.period,
    required this.onPeriod,
    required this.month,
    required this.moods,
    required this.note,
    super.key,
  });

  final List<String> periods;
  final String period;
  final ValueChanged<String> onPeriod;
  final DateTime month;

  /// By day of the month. Days without an entry are missing.
  final Map<int, Mood> moods;
  final String note;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.moodTitle,
      children: [
        _PeriodSelect(periods, period, onPeriod),
        const SizedBox(height: AppSpacing.lg),
        MoodChart(month: month, moods: moods),
        AppSection(
          title: l10n.moodSummary,
          children: [
            Row(
              children: [
                for (final mood in Mood.values)
                  Expanded(
                    child: Column(
                      children: [
                        MoodIcon(mood, size: 32),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${moods.values.where((m) => m == mood).length}',
                          style: context.text.titleMedium,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        _Note(
          text: note,
          art: AppArt.boyPortrait,
          color: context.colors.successSurface,
        ),
      ],
    );
  }
}

/// Mood by day. Touch a day to read it.
class MoodChart extends StatefulWidget {
  const MoodChart({required this.month, required this.moods, super.key});

  final DateTime month;
  final Map<int, Mood> moods;

  @override
  State<MoodChart> createState() => _MoodChartState();
}

class _MoodChartState extends State<MoodChart> {
  static const _height = 168.0;
  int? _day;

  int get _days => DateTime(widget.month.year, widget.month.month + 1, 0).day;

  void _pick(double x, double width) {
    if (widget.moods.isEmpty) return;
    final at = 1 + x / width * (_days - 1);
    setState(
      () => _day = widget.moods.keys.reduce(
        (a, b) => (a - at).abs() <= (b - at).abs() ? a : b,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final day = _day;
    final mood = widget.moods[day];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SizedBox(
              height: _height,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [for (final mood in Mood.values) MoodIcon(mood)],
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: LayoutBuilder(
                builder: (context, space) => Semantics(
                  label: l10n.moodChart(widget.moods.length),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTapDown: (d) => _pick(d.localPosition.dx, space.maxWidth),
                    onHorizontalDragUpdate: (d) =>
                        _pick(d.localPosition.dx, space.maxWidth),
                    child: CustomPaint(
                      size: Size(space.maxWidth, _height),
                      painter: _MoodPainter(
                        moods: widget.moods,
                        days: _days,
                        selected: day,
                        line: c.brandText,
                        grid: c.border,
                        surface: c.background,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 40),
          child: ExcludeSemantics(
            child: Stack(
              children: [
                for (var label = 1; label <= _days; label += 7)
                  Align(
                    heightFactor: 1,
                    alignment: Alignment(2 * (label - 1) / (_days - 1) - 1, 0),
                    child: Text(
                      '$label',
                      textScaler: TextScaler.noScaling,
                      style: context.text.labelMedium?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          mood == null
              ? l10n.moodTouch
              : '${DateFormat.MMMd(locale).format(DateTime(widget.month.year, widget.month.month, day!))}: '
                    '${mood.label(l10n)}',
          style: context.text.titleSmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _MoodPainter extends CustomPainter {
  const _MoodPainter({
    required this.moods,
    required this.days,
    required this.selected,
    required this.line,
    required this.grid,
    required this.surface,
  });

  final Map<int, Mood> moods;
  final int days;
  final int? selected;
  final Color line;
  final Color grid;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    // Lines up with the middle of the faces at the side.
    const inset = AppSizes.icon / 2;
    double y(Mood mood) =>
        inset +
        mood.index / (Mood.values.length - 1) * (size.height - 2 * inset);
    double x(int day) => (day - 1) / (days - 1) * size.width;

    final rule = Paint()..color = grid;
    for (final mood in Mood.values) {
      canvas.drawLine(Offset(0, y(mood)), Offset(size.width, y(mood)), rule);
    }
    if (selected case final day?) {
      canvas.drawLine(Offset(x(day), 0), Offset(x(day), size.height), rule);
    }
    final points = [
      for (final day in moods.keys.toList()..sort())
        (day, Offset(x(day), y(moods[day]!))),
    ];
    final stroke = Paint()
      ..color = line
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()..addPolygon([for (final (_, point) in points) point], false),
      stroke,
    );
    for (final (day, point) in points) {
      canvas
        ..drawCircle(point, day == selected ? 8 : 6, Paint()..color = surface)
        ..drawCircle(point, day == selected ? 6 : 4, Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(_MoodPainter old) =>
      old.moods != moods ||
      old.selected != selected ||
      old.line != line ||
      old.surface != surface;
}

/// Board screen 16. Drawn only; connected in Sprint 12.
class MentorView extends StatelessWidget {
  const MentorView({
    required this.greeting,
    required this.observations,
    required this.onImprove,
    super.key,
  });

  final String greeting;
  final List<String> observations;
  final VoidCallback onImprove;

  @override
  Widget build(BuildContext context) =>
      NightScope(child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return AppPage(
      title: l10n.mentorTitle,
      action: AppButton(
        label: l10n.mentorImprove,
        onPressed: () {
          onImprove();
          return null;
        },
      ),
      children: [
        const AppArtwork(AppArt.robot, height: 170),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          color: c.surfaceMuted,
          child: Text(greeting, style: context.text.titleMedium),
        ),
        const SizedBox(height: AppSpacing.xl),
        for (final text in observations)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(AppIcons.insight, color: c.brandText),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(text, style: context.text.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }
}

class _PeriodSelect extends StatelessWidget {
  const _PeriodSelect(this.periods, this.period, this.onPeriod);

  final List<String> periods;
  final String period;
  final ValueChanged<String> onPeriod;

  @override
  Widget build(BuildContext context) => AppSelect(
    label: AppLocalizations.of(context).periodLabel,
    options: {for (final name in periods) name: name},
    selected: period,
    onSelected: onPeriod,
  );
}

class _Note extends StatelessWidget {
  const _Note({
    required this.text,
    required this.art,
    required this.color,
    this.title,
  });

  final String? title;
  final String text;
  final AppArt art;
  final Color color;

  @override
  Widget build(BuildContext context) => AppCard(
    color: color,
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title case final heading?) ...[
                Text(heading, style: context.text.titleMedium),
                const SizedBox(height: AppSpacing.xs),
              ],
              Text(text, style: context.text.bodyLarge),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        AppArtwork(art, width: 72, height: 80),
      ],
    ),
  );
}
