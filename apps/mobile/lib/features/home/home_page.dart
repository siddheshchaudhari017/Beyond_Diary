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
    backdrop: _Clouds(context.colors.levelSurface),
    children: [ProfileView(builder: (_, profile) => _Dashboard(profile))],
  );
}

/// Large soft shapes behind the greeting.
class _Clouds extends CustomPainter {
  const _Clouds(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final wide = min(size.width, 620.0);
    final soft = Paint()..color = color.withValues(alpha: 0.55);
    final strong = Paint()..color = color.withValues(alpha: 0.85);
    canvas
      ..drawCircle(Offset(-wide * 0.08, wide * 0.02), wide * 0.34, soft)
      ..drawCircle(
        Offset(size.width - wide * 0.16, wide * 0.5),
        wide * 0.5,
        strong,
      )
      ..drawCircle(Offset(size.width, wide * 0.05), wide * 0.26, soft);
  }

  @override
  bool shouldRepaint(_Clouds old) => old.color != color;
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
      child: SoftWaist(
        child: AvatarView(
          avatar,
          action: widget.motivation.action,
          feeling: widget.motivation.feeling,
          reaction: _taps,
          part: waistUp(avatar),
        ),
      ),
    );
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
