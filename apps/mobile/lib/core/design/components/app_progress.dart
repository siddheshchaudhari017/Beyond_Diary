import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/night_scope.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

double _fraction(int current, int goal) =>
    goal <= 0 ? 0 : (current / goal).clamp(0, 1).toDouble();

/// Decorative bar. Always place it beside text that states the same value.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({required this.current, required this.goal, super.key});

  final int current;
  final int goal;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: AppRadii.pill,
      child: LinearProgressIndicator(
        value: _fraction(current, goal),
        minHeight: 8,
        color: context.colors.brandText,
        backgroundColor: context.colors.surfaceMuted,
      ),
    ),
  );
}

class AppProgressRing extends StatelessWidget {
  const AppProgressRing({required this.percent, super.key});

  final int percent;

  @override
  Widget build(BuildContext context) {
    // Grows with the user's text size so the number always fits.
    final size = MediaQuery.textScalerOf(context).scale(52);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: CircularProgressIndicator(
              value: _fraction(percent, 100),
              strokeAlign: CircularProgressIndicator.strokeAlignInside,
              color: context.colors.success,
              backgroundColor: context.colors.surfaceMuted,
            ),
          ),
          Center(child: Text('$percent%', style: context.text.labelMedium)),
        ],
      ),
    );
  }
}

/// The days in a row. Narrow enough to stand beside the user's character.
class StreakCard extends StatelessWidget {
  const StreakCard({
    required this.days,
    required this.message,
    this.onTap,
    super.key,
  });

  final int days;
  final String message;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      NightScope(child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: [
          BoxShadow(
            color: c.streak.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: AppCard(
        color: c.streakSurface,
        radius: AppRadii.card,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AppArtwork(AppArt.flame, height: 62),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).streakDays(days),
                    style: context.text.titleLarge?.copyWith(
                      color: c.nightAccents ? c.textPrimary : c.streak,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Flexible(child: Text(message, style: context.text.titleSmall)),
                if (onTap != null)
                  Icon(AppIcons.forward, size: 22, color: c.textPrimary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LevelCard extends StatelessWidget {
  const LevelCard({
    required this.level,
    required this.xp,
    this.title,
    this.xpGoal,
    this.picture,
    this.details,
    this.onTap,
    super.key,
  });

  final int level;
  final int xp;
  final String? title;

  /// Null until the points for each level are decided (D-19).
  final int? xpGoal;

  /// The user's own character.
  final Widget? picture;

  /// The words that invite to open more.
  final String? details;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return AppCard(
      color: c.levelSurface,
      radius: AppRadii.card,
      onTap: onTap,
      child: Row(
        children: [
          if (picture case final picture?) ...[
            Container(
              width: 92,
              height: 92,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Color.lerp(c.levelSurface, c.brand, 0.18),
                borderRadius: AppRadii.card,
              ),
              child: picture,
            ),
            const SizedBox(width: AppSpacing.lg),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.levelNumber(level),
                  style: context.text.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (title != null) Text(title!, style: context.text.bodyMedium),
                const SizedBox(height: AppSpacing.sm),
                if (xpGoal case final goal?) ...[
                  AppProgressBar(current: xp, goal: goal),
                  const SizedBox(height: AppSpacing.sm),
                ],
                // Side by side where both fit, below each other where not.
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    children: [
                      Text(
                        xpGoal == null
                            ? l10n.xpTotal(xp)
                            : l10n.xpProgress(xp, xpGoal!),
                        style: context.text.titleSmall,
                      ),
                      if (details case final details?)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                details,
                                style: context.text.titleSmall?.copyWith(
                                  color: c.brandText,
                                ),
                              ),
                            ),
                            Icon(
                              AppIcons.forward,
                              size: 20,
                              color: c.brandText,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What today asks for, such as "1 entry logged". Green once it is done.
class GoalCard extends StatelessWidget {
  const GoalCard({
    required this.label,
    required this.done,
    this.action,
    this.onTap,
    super.key,
  });

  final String label;
  final bool done;

  /// What a tap does while it is not done.
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      color: done ? c.successSurface : c.surface,
      radius: AppRadii.card,
      onTap: onTap,
      child: Row(
        children: [
          const ExcludeSemantics(
            child: SizedBox.square(
              dimension: 52,
              child: CustomPaint(painter: _TargetPainter()),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.titleMedium),
                if (action case final action?)
                  Text(
                    action,
                    style: context.text.titleSmall?.copyWith(
                      color: c.brandText,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          if (done)
            Icon(
              AppIcons.done,
              color: c.success,
              size: 30,
              semanticLabel: AppLocalizations.of(context).stateDone,
            )
          else
            Icon(AppIcons.forward, color: c.brandText),
        ],
      ),
    );
  }
}

/// A target with an arrow in its middle.
class _TargetPainter extends CustomPainter {
  const _TargetPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 52);
    const middle = Offset(24, 28);
    for (final (i, r) in const [22.0, 16.0, 10.0, 4.5].indexed) {
      canvas.drawCircle(
        middle,
        r,
        Paint()..color = i.isEven ? TargetColors.ring : TargetColors.gap,
      );
    }
    final shaft = Paint()
      ..color = TargetColors.arrow
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(middle, const Offset(42, 10), shaft)
      ..drawLine(const Offset(41, 11), const Offset(41, 3), shaft)
      ..drawLine(const Offset(41, 11), const Offset(49, 11), shaft)
      ..drawLine(const Offset(36, 16), const Offset(36, 8), shaft)
      ..drawLine(const Offset(36, 16), const Offset(44, 16), shaft);
  }

  @override
  bool shouldRepaint(_TargetPainter old) => false;
}

/// An achievement. State is shown by icon and text, not only colour.
class BadgeRow extends StatelessWidget {
  const BadgeRow({
    required this.name,
    required this.description,
    required this.current,
    required this.goal,
    required this.unlocked,
    super.key,
  });

  final String name;
  final String description;
  final int current;
  final int goal;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    return AppCard(
      color: unlocked ? c.warningSurface : null,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.text.titleMedium),
                Text(description, style: context.text.bodyMedium),
                if (!unlocked) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppProgressBar(current: current, goal: goal),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.progressCount(current, goal),
                    style: context.text.labelMedium,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Icon(
            unlocked ? AppIcons.starSelected : AppIcons.locked,
            color: unlocked ? c.highlight : c.textSecondary,
            semanticLabel: unlocked ? l10n.stateUnlocked : l10n.stateLocked,
          ),
        ],
      ),
    );
  }
}

/// A number with its name, laid flat on the page.
class StatTile extends StatelessWidget {
  const StatTile({required this.value, required this.label, super.key});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      children: [
        Text(value, style: context.text.titleLarge),
        Text(label, style: context.text.bodySmall, textAlign: TextAlign.center),
      ],
    ),
  );
}
