import 'dart:async';
import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:beyond_diary/features/journal/journey_road.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// What stands at the end of the days already loaded.
enum JourneyEnd {
  /// Nothing earlier exists.
  start,
  loading,
  error,

  /// The road goes on without a word, for a diary without entries.
  none,
}

/// One sign on the road: a day with its entries, newest first, or a sign that
/// has something else to say.
class JourneyStop {
  const JourneyStop.day(DateTime this.date, this.entries) : end = null;
  const JourneyStop.today(DateTime this.date) : entries = const [], end = null;
  const JourneyStop.end(JourneyEnd this.end) : date = null, entries = const [];

  final DateTime? date;
  final List<EntrySummary> entries;
  final JourneyEnd? end;

  /// How the day ended, as in the calendar.
  Feeling? get feeling {
    for (final entry in entries) {
      if (entry.feeling != null) return entry.feeling;
    }
    return null;
  }

  /// The entries as signs. Days with several entries get one sign. [today]
  /// gets a sign even when nothing is written yet; null leaves it out.
  static List<JourneyStop> from(
    List<EntrySummary> entries, {
    required DateTime? today,
    required JourneyEnd end,
  }) {
    final days = <DateTime, List<EntrySummary>>{};
    for (final entry in entries) {
      (days[entry.date] ??= []).add(entry);
    }
    return [
      if (today != null &&
          (entries.isEmpty || entries.first.date.isBefore(today)))
        JourneyStop.today(today),
      for (final MapEntry(:key, :value) in days.entries)
        JourneyStop.day(key, value),
      if (end != JourneyEnd.none) JourneyStop.end(end),
    ];
  }
}

/// The numbers below the road. Null while a number is not known.
typedef JourneyStats = ({int? memories, Feeling? mood, String? milestone});

/// The diary as a road. The boy stands at one day and points at its sign;
/// scrolling brings the earlier days closer.
class JourneyView extends ConsumerStatefulWidget {
  const JourneyView({
    required this.stops,
    required this.stats,
    required this.actions,
    required this.list,
    required this.onEntry,
    required this.onWrite,
    required this.onMood,
    required this.onMilestones,
    required this.onRetry,
    this.problem,
    this.onNearEnd,
    this.onRefresh,
    super.key,
  });

  /// Never empty.
  final List<JourneyStop> stops;
  final JourneyStats stats;
  final List<Widget> actions;

  /// The same days one below the other. Used with a screen reader, with very
  /// large text and on screens too low for the road.
  final Widget list;
  final ValueChanged<EntrySummary> onEntry;
  final VoidCallback onWrite;
  final VoidCallback onMood;
  final VoidCallback onMilestones;
  final VoidCallback onRetry;

  /// Why earlier days could not be loaded, for the user.
  final String? problem;

  /// Only a few loaded days are left ahead.
  final VoidCallback? onNearEnd;
  final Future<void> Function()? onRefresh;

  @override
  ConsumerState<JourneyView> createState() => _JourneyViewState();
}

class _JourneyViewState extends ConsumerState<JourneyView>
    with SingleTickerProviderStateMixin {
  /// How far a finger moves from one sign to the next.
  static const _step = 150.0;

  final _scroll = ScrollController();
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 1),
  );

  /// Which entry of a day with several is shown.
  final _chosen = <DateTime, int>{};

  /// The stop where the last movement ended.
  int _rested = 0;
  int _felt = 0;
  Timer? _settling;

  double get _at => _scroll.hasClients
      ? (_scroll.offset / _step).clamp(0.0, widget.stops.length - 1.0)
      : 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_moved);
    _askForMore();
  }

  @override
  void didUpdateWidget(JourneyView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _askForMore();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AppMotion.alive(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _settling?.cancel();
    _scroll.dispose();
    _clock.dispose();
    super.dispose();
  }

  void _askForMore() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _at > widget.stops.length - 7) widget.onNearEnd?.call();
  });

  void _moved() {
    final now = _at.round();
    if (now == _felt) return;
    _felt = now;
    unawaited(HapticFeedback.selectionClick());
    _askForMore();
  }

  bool _onScroll(ScrollNotification notice) {
    if (notice.depth != 0) return false;
    if (notice is ScrollEndNotification) {
      // A wheel sends many small movements, so wait until they are over.
      _settling?.cancel();
      _settling = Timer(const Duration(milliseconds: 90), _settle);
    } else if (notice is ScrollStartNotification) {
      _settling?.cancel();
    }
    return false;
  }

  /// A sign always comes to rest in front of the boy. A short push is enough
  /// for the next one.
  void _settle() {
    if (!mounted || !_scroll.hasClients) return;
    final away = _at - _rested;
    final target = away.abs() > 0.2 && away.abs() < 1
        ? _rested + away.sign.toInt()
        : _at.round();
    _rested = target;
    if ((_scroll.offset - target * _step).abs() > 0.5) _goTo(target);
  }

  void _goTo(int stop) {
    _rested = stop;
    final offset = stop * _step;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(offset);
      return;
    }
    final far = (_scroll.offset - offset).abs() / _step;
    unawaited(
      _scroll.animateTo(
        offset,
        duration: Duration(milliseconds: min(1200, 320 + (far * 90).round())),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  EntrySummary _entry(JourneyStop stop) =>
      stop.entries[min(_chosen[stop.date] ?? 0, stop.entries.length - 1)];

  Feeling? _feelingAt(int index) {
    final stop = widget.stops[index.clamp(0, widget.stops.length - 1)];
    if (stop.end == JourneyEnd.start) return Feeling.excited;
    if (stop.end == JourneyEnd.error) return Feeling.stressed;
    if (stop.entries.isEmpty) return null;
    return _entry(stop).feeling;
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final textScale = media.textScaler.scale(1);
    if (media.accessibleNavigation || textScale > 1.35) return widget.list;
    return LayoutBuilder(
      builder: (context, space) {
        final body = space.maxHeight - kToolbarHeight - media.padding.top;
        final plan = _Plan.of(Size(space.maxWidth, body), textScale);
        return plan == null ? widget.list : _road(context, plan);
      },
    );
  }

  Widget _road(BuildContext context, _Plan plan) {
    final scroll = CustomScrollView(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // The scene stays where it is and draws the distance scrolled.
        SliverPersistentHeader(
          pinned: true,
          delegate: _Pinned(
            plan.size.height,
            FocusTraversalGroup(
              // Moving through the buttons with a keyboard must not scroll
              // the road, as they are always in view.
              policy: ReadingOrderTraversalPolicy(
                requestFocusCallback: (
                  node, {
                  alignment,
                  alignmentPolicy,
                  curve,
                  duration,
                }) => node.requestFocus(),
              ),
              child: Builder(builder: (context) => _scene(context, plan)),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(height: (widget.stops.length - 1) * _step),
        ),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).timelineTitle),
        actions: widget.actions,
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            scrollbars: false,
            // The website can also be pulled along with a mouse.
            dragDevices: PointerDeviceKind.values.toSet(),
          ),
          child: widget.onRefresh == null
              ? scroll
              : RefreshIndicator(
                  onRefresh: widget.onRefresh!,
                  color: context.colors.brandText,
                  backgroundColor: context.colors.surface,
                  child: scroll,
                ),
        ),
      ),
    );
  }

  Widget _scene(BuildContext context, _Plan plan) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: JourneyPainter(
                position: () => _at,
                clock: _clock,
                feelingAt: _feelingAt,
                avatar: ref.watch(userAvatarProvider),
                colors: JourneyColors.of(context),
                sky: context.colors.background,
                foot: plan.foot,
                scale: plan.scale,
                repaint: Listenable.merge([_scroll, _clock]),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _scroll,
            builder: (context, _) => Stack(children: _signs(context, plan)),
          ),
        ),
        if (plan.tagline)
          Positioned(
            top: AppSpacing.sm,
            left: AppSpacing.page,
            right: AppSpacing.page,
            height: 32,
            child: Center(
              child: _Pill(
                icon: AppIcons.insight,
                text: l10n.journeyTagline,
                color: context.colors.levelSurface,
              ),
            ),
          ),
        Positioned(
          top: plan.cardTop,
          left: plan.side,
          right: plan.side,
          height: plan.foot.dy - plan.cardTop,
          child: AnimatedBuilder(
            animation: _scroll,
            builder: (context, _) => _card(context, plan),
          ),
        ),
        if (plan.stats)
          Positioned(
            left: plan.side,
            right: plan.side,
            bottom: AppSpacing.md,
            child: _Stats(
              widget.stats,
              onMood: widget.onMood,
              onMilestones: widget.onMilestones,
            ),
          ),
        if (widget.stops.length > 1)
          Positioned(
            left: plan.side,
            right: plan.side,
            bottom: plan.stats
                ? _Plan.statsHeight + AppSpacing.lg
                : AppSpacing.md,
            child: AnimatedBuilder(
              animation: _scroll,
              builder: (_, child) => IgnorePointer(
                child: Opacity(
                  opacity: (1 - _at * 2.5).clamp(0, 1),
                  child: child,
                ),
              ),
              child: Center(
                child: _Pill(
                  icon: AppIcons.scrollUp,
                  text: l10n.journeySwipe,
                  color: context.colors.surface,
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _signs(BuildContext context, _Plan plan) {
    final at = _at;
    final empty = widget.stops.length == 1 && widget.stops[0].entries.isEmpty;
    final last = empty ? 2 : widget.stops.length - 1;
    return [
      // The farthest first, so nearer signs cover them.
      for (var i = min(last, (at + 2.8).floor()); i >= at.floor(); i--)
        ?_sign(
          context,
          plan,
          i,
          i - at,
          i < widget.stops.length ? widget.stops[i] : null,
        ),
    ];
  }

  Widget? _sign(
    BuildContext context,
    _Plan plan,
    int index,
    double d,
    JourneyStop? stop,
  ) {
    final opacity = d < 0
        ? (1 + d * 2.4).clamp(0.0, 1.0)
        : ((2.8 - d) / 0.6).clamp(0.0, 1.0);
    if (opacity == 0) return null;
    final size = JourneyRoad.scale(d) * plan.scale;
    final foot = plan.onScreen(JourneyRoad.foot(d));
    const radius = JourneyRoad.signRadius;
    final width = 2 * radius * size;
    final bubble = d > 0.55 && stop?.feeling != null;
    return Positioned(
      left: foot.dx - 60,
      width: 120,
      bottom: plan.size.height - foot.dy,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          alignment: Alignment.bottomCenter,
          // Leans into the wind while it moves.
          angle: 0.05 * sin(d * 2 * pi),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (bubble)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Opacity(
                    opacity: ((d - 0.55) / 0.35).clamp(0, 1),
                    child: Transform.translate(
                      // Stays on the screen beside the last sign.
                      offset: Offset(
                        -max(0.0, foot.dx + 48 - plan.size.width),
                        0,
                      ),
                      child: _MoodBubble(stop!.feeling!),
                    ),
                  ),
                ),
              SizedBox(
                width: width,
                height: (2 * radius + JourneyRoad.post) * size,
                child: _Sign(
                  stop,
                  onTap: stop == null
                      ? null
                      : () => (_at - index).abs() < 0.5
                            ? _open(stop)
                            : _goTo(index),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(JourneyStop stop) {
    if (stop.entries.isNotEmpty) {
      widget.onEntry(_entry(stop));
    } else if (stop.date != null) {
      widget.onWrite();
    }
  }

  Widget _card(BuildContext context, _Plan plan) {
    final at = _at;
    final index = at.round();
    // Gone halfway between two signs, where its words change.
    final shown = (1 - (at - index).abs() * 2.4).clamp(0.0, 1.0);
    if (shown == 0) return const SizedBox.shrink();
    final stop = widget.stops[index];
    return IgnorePointer(
      ignoring: shown < 0.6,
      child: Opacity(
        opacity: shown,
        child: Transform.translate(
          offset: Offset(0, 22 * (1 - shown) * (at > index ? -1 : 1)),
          child: Transform.scale(
            scale: 0.88 + 0.12 * shown,
            alignment: Alignment.bottomCenter,
            child: CustomPaint(
              painter: _StemPainter(
                x: plan.foot.dx - plan.side,
                from: plan.cardHeight,
                to: plan.foot.dy - plan.cardTop - plan.signTop,
                color: context.colors.surface,
                line: JourneyColors.post,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: plan.cardHeight,
                  width: double.infinity,
                  child: _DayCard(
                    stop,
                    shownEntry: stop.entries.isEmpty
                        ? 0
                        : stop.entries.indexOf(_entry(stop)),
                    onOpen: () => _open(stop),
                    onNext: () => setState(() {
                      final next = stop.entries.indexOf(_entry(stop)) + 1;
                      _chosen[stop.date!] = next % stop.entries.length;
                    }),
                    onRetry: widget.onRetry,
                    problem: widget.problem,
                    onBack: () => _goTo(0),
                    first: widget.stops.length == 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Where everything stands on a screen of [size].
class _Plan {
  const _Plan._(
    this.size,
    this.scale,
    this.cardTop,
    this.cardHeight,
    this.foot, {
    required this.tagline,
    required this.stats,
  });

  /// Null when the road does not fit.
  static _Plan? of(Size size, double textScale) {
    _Plan? make({required bool stats}) {
      final tagline = size.height >= 640 && textScale < 1.15;
      final top = AppSpacing.md + (tagline ? 34 : 0);
      final card = 154 * textScale;
      final free =
          size.height -
          top -
          card -
          (stats ? statsHeight + AppSpacing.lg : AppSpacing.sm);
      const needed = 24 + 2 * JourneyRoad.signRadius + JourneyRoad.post + 124;
      final scale = min(
        min(size.width / JourneyRoad.width, free / needed),
        1.5,
      );
      if (scale < 0.68) return null;
      final spare = min(free - needed * scale, 170.0);
      return _Plan._(
        size,
        scale,
        top,
        card,
        Offset(
          size.width / 2 + (JourneyRoad.footX - JourneyRoad.width / 2) * scale,
          top +
              card +
              24 * scale +
              spare * 0.3 +
              (2 * JourneyRoad.signRadius + JourneyRoad.post) * scale,
        ),
        tagline: tagline,
        stats: stats,
      );
    }

    return make(stats: true) ?? make(stats: false);
  }

  static const statsHeight = 84.0;

  final Size size;
  final double scale;
  final double cardTop;
  final double cardHeight;

  /// Where the first sign meets the ground.
  final Offset foot;
  final bool tagline;
  final bool stats;

  double get side =>
      max(AppSpacing.lg, (size.width - AppSizes.maxContentWidth) / 2);

  double get signTop => (2 * JourneyRoad.signRadius + JourneyRoad.post) * scale;

  Offset onScreen(Offset place) => Offset(
    foot.dx + (place.dx - JourneyRoad.footX) * scale,
    foot.dy + place.dy * scale,
  );
}

class _Pinned extends SliverPersistentHeaderDelegate {
  const _Pinned(this.height, this.child);

  final double height;
  final Widget child;

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      SizedBox.expand(child: child);

  @override
  bool shouldRebuild(_Pinned oldDelegate) => true;
}

/// The yellow road sign with its date, or what it says instead.
class _Sign extends StatelessWidget {
  const _Sign(this.stop, {required this.onTap});

  /// Null is a sign for a day still to come.
  final JourneyStop? stop;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = stop?.date;
    final (IconData icon, String top, String? below) = switch (stop) {
      null => (AppIcons.star, l10n.journeySoon, null),
      JourneyStop(end: JourneyEnd.start) => (
        AppIcons.start,
        l10n.journeyStart,
        null,
      ),
      JourneyStop(end: JourneyEnd.error) => (AppIcons.again, '!', null),
      JourneyStop(end: JourneyEnd()) => (AppIcons.more, '…', null),
      JourneyStop(entries: []) => (AppIcons.today, l10n.journeyToday, null),
      _ => (
        AppIcons.calendar,
        DateFormat.d(locale).format(date!),
        DateFormat.MMM(locale).format(date),
      ),
    };
    final (color, low, ink) = switch (stop) {
      null || JourneyStop(end: JourneyEnd.loading) => (
        JourneyColors.blank,
        JourneyColors.blankLow,
        JourneyColors.blankInk,
      ),
      JourneyStop(end: JourneyEnd.start) => (
        JourneyColors.start,
        JourneyColors.startLow,
        JourneyColors.startInk,
      ),
      _ => (JourneyColors.sign, JourneyColors.signLow, JourneyColors.signInk),
    };
    TextStyle? style(double size) => context.text.titleLarge?.copyWith(
      color: ink,
      fontSize: size,
      height: 1.08,
      fontWeight: FontWeight.w800,
      fontVariations: const [FontVariation.weight(800)],
    );
    final sign = CustomPaint(
      painter: _SignPainter(color, low, ink),
      child: FittedBox(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 2 * JourneyRoad.signRadius,
          height: 2 * JourneyRoad.signRadius + JourneyRoad.post,
          child: Padding(
            padding: const EdgeInsets.only(bottom: JourneyRoad.post),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 21, color: ink),
                Text(
                  top,
                  textScaler: TextScaler.noScaling,
                  style: style(below == null ? 18 : 25),
                ),
                if (below != null)
                  Text(
                    below,
                    textScaler: TextScaler.noScaling,
                    style: style(18),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (onTap == null) return ExcludeSemantics(child: sign);
    return Semantics(
      button: true,
      label: [
        if (date != null) DateFormat.yMMMMd(locale).format(date) else top,
        ?stop?.feeling?.label(l10n),
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: sign,
      ),
    );
  }
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.color, this.low, this.ink);

  final Color color;
  final Color low;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = JourneyRoad.signRadius;
    canvas.scale(size.width / (2 * radius));
    const middle = Offset(radius, radius);
    const pole = Rect.fromLTRB(
      radius - 7,
      radius,
      radius + 7,
      2 * radius + JourneyRoad.post,
    );
    canvas
      ..drawOval(
        Rect.fromCenter(center: pole.bottomCenter, width: 42, height: 11),
        Paint()..color = JourneyColors.shadow.withValues(alpha: 0.22),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(pole, const Radius.circular(4)),
        Paint()
          ..shader = const LinearGradient(
            colors: [
              JourneyColors.post,
              JourneyColors.postLight,
              JourneyColors.post,
            ],
          ).createShader(pole),
      );
    // A square with round corners standing on one of them.
    RRect plate(double half, double corner) => RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 2 * half, height: 2 * half),
      Radius.circular(corner),
    );
    const half = radius * 0.755;
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..rotate(pi / 4)
      ..drawRRect(
        plate(half, 11).shift(const Offset(3, 3)),
        Paint()..color = JourneyColors.shadow.withValues(alpha: 0.2),
      )
      ..drawRRect(
        plate(half, 11),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, low],
          ).createShader(plate(half, 11).outerRect),
      )
      ..drawRRect(
        plate(half - 5, 7),
        Paint()
          ..color = ink.withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SignPainter old) => old.color != color;
}

class _MoodBubble extends StatelessWidget {
  const _MoodBubble(this.feeling);

  final Feeling feeling;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadii.pill,
        border: Border.all(color: context.colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 3, 8, 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MoodIcon(feeling.mood, size: 16),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                feeling.label(AppLocalizations.of(context)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, borderRadius: AppRadii.pill),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 6,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: context.colors.brandText),
          const SizedBox(width: 6),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text, style: context.text.titleSmall),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The arrow below the card and the line to its sign.
class _StemPainter extends CustomPainter {
  const _StemPainter({
    required this.x,
    required this.from,
    required this.to,
    required this.color,
    required this.line,
  });

  final double x;
  final double from;
  final double to;
  final Color color;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..drawLine(
      Offset(x, from),
      Offset(x, to + 4),
      Paint()
        ..color = line
        ..strokeWidth = 2.5,
    )
    ..drawPath(
      Path()
        ..moveTo(x - 10, from - 2)
        ..lineTo(x + 10, from - 2)
        ..lineTo(x, from + 9)
        ..close(),
      Paint()..color = color,
    );

  /// Lets touches through to the signs behind the card.
  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_StemPainter old) =>
      old.x != x || old.from != from || old.to != to || old.color != color;
}

/// What happened on the day in front of the boy.
class _DayCard extends StatelessWidget {
  const _DayCard(
    this.stop, {
    required this.shownEntry,
    required this.onOpen,
    required this.onNext,
    required this.onRetry,
    required this.problem,
    required this.onBack,
    required this.first,
  });

  final JourneyStop stop;
  final int shownEntry;
  final VoidCallback onOpen;
  final VoidCallback onNext;
  final VoidCallback onRetry;
  final String? problem;
  final VoidCallback onBack;

  /// Whether nothing was ever written.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final entry = stop.entries.isEmpty ? null : stop.entries[shownEntry];
    final date = stop.date;
    final (icon, title, text) = switch (stop) {
      JourneyStop(end: JourneyEnd.start) => (
        AppIcons.start,
        l10n.journeyStartTitle,
        l10n.journeyStartBody,
      ),
      JourneyStop(end: JourneyEnd.error) => (
        AppIcons.error,
        l10n.journalMoreError,
        problem ?? l10n.errorUnknown,
      ),
      JourneyStop(end: JourneyEnd()) => (
        AppIcons.history,
        l10n.journeyLoading,
        '',
      ),
      _ => (
        AppIcons.calendar,
        DateFormat('d MMM, y', locale).format(date!),
        entry?.title ?? (first ? l10n.journeyFirstBody : l10n.journeyTodayBody),
      ),
    };
    final several = stop.entries.length > 1;
    final feeling = entry?.feeling;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadii.large,
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: JourneyColors.shadow.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: AppSizes.iconSmall, color: c.brandText),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                ),
                if (entry?.bookmarked ?? false)
                  Icon(
                    AppIcons.starSelected,
                    size: AppSizes.iconSmall,
                    color: c.highlight,
                    semanticLabel: l10n.stateBookmarked,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Expanded(
              child: stop.end == JourneyEnd.loading
                  ? Center(
                      child: SizedBox.square(
                        dimension: AppSizes.icon,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: c.brandText,
                          // Tests and reduced motion get a still picture.
                          value: AppMotion.alive(context) ? null : 0.7,
                        ),
                      ),
                    )
                  : Text(
                      text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyLarge,
                    ),
            ),
            if (stop.end != JourneyEnd.loading)
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: feeling == null
                          ? const SizedBox.shrink()
                          : _FeelingChip(feeling),
                    ),
                  ),
                  if (several)
                    Semantics(
                      button: true,
                      label:
                          '${l10n.journeyNextEntry}, '
                          '${l10n.journeyCount(shownEntry + 1, stop.entries.length)}',
                      excludeSemantics: true,
                      onTap: onNext,
                      child: TextButton.icon(
                        onPressed: onNext,
                        iconAlignment: IconAlignment.end,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                          minimumSize: const Size(48, 48),
                        ),
                        icon: Icon(AppIcons.forward, color: c.brandText),
                        label: Text(
                          l10n.journeyCount(
                            shownEntry + 1,
                            stop.entries.length,
                          ),
                          style: context.text.titleSmall?.copyWith(
                            color: c.brandText,
                          ),
                        ),
                      ),
                    ),
                  switch (stop) {
                    JourneyStop(end: JourneyEnd.start) => _CardButton(
                      l10n.journeyBackToNow,
                      onBack,
                    ),
                    JourneyStop(end: JourneyEnd.error) => _CardButton(
                      l10n.actionRetry,
                      onRetry,
                    ),
                    JourneyStop(entries: []) => _CardButton(
                      l10n.journalWrite,
                      onOpen,
                    ),
                    _ => _CardButton(l10n.journeyReadMore, onOpen),
                  },
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _FeelingChip extends StatelessWidget {
  const _FeelingChip(this.feeling);

  final Feeling feeling;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.warningSurface,
      borderRadius: AppRadii.pill,
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(6, 5, 12, 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(child: MoodFace.of(feeling, size: 32)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              feeling.label(AppLocalizations.of(context)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The small main action of the card. The touch area is larger than it looks.
class _CardButton extends StatelessWidget {
  const _CardButton(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: c.brandGradient,
                borderRadius: AppRadii.pill,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: context.text.titleSmall?.copyWith(
                        color: c.onBrand,
                      ),
                    ),
                    Icon(
                      AppIcons.forward,
                      size: AppSizes.iconSmall,
                      color: c.onBrand,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats(this.stats, {required this.onMood, required this.onMilestones});

  final JourneyStats stats;
  final VoidCallback onMood;
  final VoidCallback onMilestones;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    Widget fact(Widget icon, String label, String value, VoidCallback? onTap) =>
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              button: onTap != null,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ExcludeSemantics(child: icon),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: context.text.labelSmall?.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: context.text.titleSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
    final line = SizedBox(height: 44, child: VerticalDivider(color: c.border));
    return SizedBox(
      height: _Plan.statsHeight,
      child: Material(
        color: c.surface,
        elevation: 3,
        shadowColor: JourneyColors.shadow.withValues(alpha: 0.3),
        surfaceTintColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.large,
          side: BorderSide(color: c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            fact(
              Icon(AppIcons.achievement, size: 22, color: c.brandText),
              l10n.journeyMemories,
              stats.memories == null ? '–' : '${stats.memories}',
              null,
            ),
            line,
            fact(
              stats.mood == null
                  ? Icon(AppIcons.mood, size: 22, color: c.brandText)
                  : MoodFace.of(stats.mood!, size: 30),
              l10n.journeyMood,
              stats.mood == null
                  ? l10n.journeyNone
                  : l10n.journeyMostly(stats.mood!.label(l10n)),
              onMood,
            ),
            line,
            fact(
              Icon(AppIcons.chart, size: 22, color: c.brandText),
              l10n.journeyMilestone,
              stats.milestone ?? l10n.journeyNone,
              onMilestones,
            ),
          ],
        ),
      ),
    );
  }
}
