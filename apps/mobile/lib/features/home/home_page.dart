import 'dart:math';

import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/home/motivation.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/features/profile/profile_view.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The owner's Home design of January 2027 (D-57). The bell opens the reminder
/// settings (D-44).
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    backdrop: _Pebbles(
      PebbleColors.of(context),
      MediaQuery.paddingOf(context).top,
    ),
    children: [ProfileView(builder: (_, profile) => _Dashboard(profile))],
  );
}

/// Smooth pebbles behind the greeting: one in the upper corner, one at the far
/// edge beside the character and one behind the streak.
class _Pebbles extends CustomPainter {
  const _Pebbles(this.colors, this.top);

  final PebbleColors colors;

  /// Where the page begins below the status bar.
  final double top;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.page);
    // One unit is the width of a phone. On wide screens they do not grow on.
    final unit = min(size.width, 520.0);

    void pebble(
      double from,
      List<(double, double)> points, {
      required Alignment palest,
    }) {
      final spots = [
        for (final (x, y) in points) Offset(from + x * unit, top + y * unit),
      ];
      // A smooth closed line through every point.
      final path = Path()..moveTo(spots.first.dx, spots.first.dy);
      Offset at(int i) => spots[i % spots.length];
      for (var i = 0; i < spots.length; i++) {
        final before = at(i + spots.length - 1);
        final (here, next, after) = (at(i), at(i + 1), at(i + 2));
        final out = here + (next - before) / 6;
        final into = next - (after - here) / 6;
        path.cubicTo(out.dx, out.dy, into.dx, into.dy, next.dx, next.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: palest,
            end: -palest,
            colors: [colors.pale, colors.strong],
          ).createShader(path.getBounds()),
      );
    }

    pebble(size.width, const [
      (-0.40, -0.16),
      (-0.48, 0.10),
      (-0.55, 0.22),
      (-0.49, 0.32),
      (-0.36, 0.38),
      (-0.25, 0.45),
      (-0.11, 0.46),
      (0.06, 0.36),
      (0.12, 0.10),
      (0.00, -0.26),
    ], palest: Alignment.topLeft);
    pebble(size.width, const [
      (0.05, 0.50),
      (-0.05, 0.53),
      (-0.11, 0.61),
      (-0.12, 0.71),
      (-0.07, 0.82),
      (0.05, 0.90),
      (0.14, 0.70),
    ], palest: Alignment.topRight);
    pebble(0, const [
      (-0.06, 0.49),
      (0.07, 0.48),
      (0.16, 0.52),
      (0.27, 0.55),
      (0.36, 0.64),
      (0.32, 0.78),
      (0.12, 0.80),
      (-0.08, 0.73),
    ], palest: Alignment.bottomRight);
  }

  @override
  bool shouldRepaint(_Pebbles old) => old.colors != colors || old.top != top;
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard(this.profile);

  final Profile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final motivation =
        ref.watch(motivationProvider).value ?? motivationFrom(profile);
    final written = profile.entriesToday > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ProfilePicture(profile, size: 56),
            const Spacer(),
            AppIconButton(
              icon: AppIcons.search,
              label: l10n.actionSearch,
              onPressed: () => context.push(AppRoutes.search),
            ),
            AppIconButton(
              icon: AppIcons.notifications,
              label: l10n.reminderTitle,
              onPressed: () => context.push(AppRoutes.reminder),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _Welcome(profile, motivation),
        AppSection(
          title: l10n.homeProgress,
          children: [
            LevelCard(
              level: profile.level,
              xp: profile.xp,
              xpGoal: profile.xpGoal,
              details: l10n.homeDetails,
              picture: AvatarPicture(
                ref.watch(userAvatarProvider),
                part: AvatarPicture.face,
              ),
              onTap: () => context.push(AppRoutes.achievements),
            ),
          ],
        ),
        AppSection(
          title: l10n.homeToday,
          children: [
            GoalCard(
              label: written
                  ? l10n.homeLogged(profile.entriesToday)
                  : l10n.homeNothingToday,
              done: written,
              action: written ? null : l10n.homeWrite,
              onTap: written ? null : () => context.push(AppRoutes.capture),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.homeJourney,
              icon: AppIcons.onward,
              iconAtEnd: true,
              onPressed: () {
                context.go(AppRoutes.journal);
                return null;
              },
            ),
          ],
        ),
        AppSection(title: l10n.homeExplore, children: const [_Explore()]),
      ],
    );
  }
}

/// The greeting and the streak, with the user's own character beside them. Its
/// face, its hands and its words follow what was written in the diary.
class _Welcome extends StatelessWidget {
  const _Welcome(this.profile, this.motivation);

  final Profile profile;
  final Motivation motivation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.homeGreeting(profile.name.trim().split(RegExp(r'\s+')).first),
            style: context.text.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          motivation.sentence(l10n),
          style: context.text.titleMedium?.copyWith(
            color: context.colors.textSecondary,
            height: 1.3,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        CustomPaint(
          size: const Size(84, 12),
          painter: _StrokePainter(context.colors.brand),
        ),
      ],
    );
    final streak = StreakCard(
      days: profile.streak,
      message: motivation.cheer(l10n),
      onTap: () => context.push(AppRoutes.streak),
    );
    // Large words need the whole width.
    if (MediaQuery.textScalerOf(context).scale(1) >= 1.5) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          words,
          SizedBox(height: 240, child: Center(child: _Character(motivation))),
          streak,
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, space) {
        final wide = space.maxWidth;
        final picture = (wide * 0.64).clamp(180.0, 300.0);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              end: wide < 480 ? -AppSpacing.md : wide * 0.06,
              bottom: 0,
              width: picture,
              child: _Character(motivation),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: picture * 1.18),
              child: SizedBox(
                width: wide * 0.55,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    words,
                    Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.lg,
                        bottom: AppSpacing.sm,
                      ),
                      child: streak,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Jumps for joy when it is tapped.
class _Character extends ConsumerStatefulWidget {
  const _Character(this.motivation);

  final Motivation motivation;

  @override
  ConsumerState<_Character> createState() => _CharacterState();
}

class _CharacterState extends ConsumerState<_Character> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) {
    final avatar = ref.watch(userAvatarProvider);
    return GestureDetector(
      excludeFromSemantics: true,
      onTap: () => setState(() => _taps++),
      child: CustomPaint(
        painter: _ShadowPainter(PebbleColors.of(context).shadow),
        child: RoundWaist(
          slope: 0.06,
          child: AvatarView(
            avatar,
            action: widget.motivation.action,
            feeling: widget.motivation.feeling,
            reaction: _taps,
            part: waistUp(avatar),
          ),
        ),
      ),
    );
  }
}

/// The soft shadow that lifts the character off the page.
class _ShadowPainter extends CustomPainter {
  const _ShadowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    void glow(Rect box, double alpha) => canvas.drawOval(
      box,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: alpha * 0.45),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.55, 1],
          transform: _Squeeze(box),
        ).createShader(box),
    );
    final (w, h) = (size.width, size.height);
    glow(Rect.fromLTRB(w * 0.2, h * 0.08, w * 1.0, h * 1.02), 0.3);
    glow(Rect.fromLTRB(w * 0.16, h * 0.93, w * 0.9, h * 1.07), 0.4);
  }

  @override
  bool shouldRepaint(_ShadowPainter old) => old.color != color;
}

/// Turns the round gradient into the oval of its box.
class _Squeeze extends GradientTransform {
  const _Squeeze(this.box);

  final Rect box;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final short = box.shortestSide;
    return Matrix4.identity()
      ..translateByDouble(box.center.dx, box.center.dy, 0, 1)
      ..scaleByDouble(box.width / short, box.height / short, 1, 1)
      ..translateByDouble(-box.center.dx, -box.center.dy, 0, 1);
  }
}

/// A line drawn by hand.
class _StrokePainter extends CustomPainter {
  const _StrokePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(3, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.45,
        -size.height * 0.1,
        size.width - 3,
        size.height * 0.45,
      ),
    Paint()
      ..color = color.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round,
  );

  @override
  bool shouldRepaint(_StrokePainter old) => old.color != color;
}

/// The way to everything that grows out of the diary.
class _Explore extends StatelessWidget {
  const _Explore();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (AppIcons.chart, l10n.insightsTitle, AppRoutes.insights),
      (AppIcons.mood, l10n.moodTitle, AppRoutes.mood),
      (AppIcons.mentor, l10n.mentorTitle, AppRoutes.mentor),
      (AppIcons.history, l10n.timeMachineTitle, AppRoutes.timeMachine),
      (AppIcons.letter, l10n.lettersTitle, AppRoutes.letters),
      (AppIcons.movie, l10n.movieTitle, AppRoutes.movie),
      (AppIcons.podcast, l10n.podcastTitle, AppRoutes.podcast),
      (AppIcons.share, l10n.shareTitle, AppRoutes.shareHighlights),
    ];
    return LayoutBuilder(
      builder: (context, space) {
        final large = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
        final columns = large ? 1 : (space.maxWidth >= 480 ? 4 : 2);
        final width =
            (space.maxWidth - (columns - 1) * AppSpacing.md) / columns;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final (icon, label, path) in items)
              SizedBox(
                width: width,
                child: AppCard(
                  onTap: () => context.push(path),
                  child: Column(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: context.colors.levelSurface,
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Icon(
                            icon,
                            size: 56,
                            color: context.colors.brandText,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: context.text.titleSmall,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
