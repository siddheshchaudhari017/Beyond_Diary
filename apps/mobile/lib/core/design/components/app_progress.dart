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

/// A card with a big picture standing on its lower edge, as on board screen 3.
class _PictureCard extends StatelessWidget {
  const _PictureCard({
    required this.color,
    required this.picture,
    required this.onTap,
    required this.child,
    this.pictureFirst = false,
  });

  final Color color;
  final Widget picture;
  final bool pictureFirst;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Large text needs the whole width.
    final roomy = MediaQuery.textScalerOf(context).scale(1) < 1.5;
    return AppCard(
      color: color,
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, space) {
          final width = space.maxWidth * 0.5;
          final height = (width * 1.18).clamp(150.0, 264.0);
          return Stack(
            children: [
              if (roomy)
                PositionedDirectional(
                  start: pictureFirst ? 0 : null,
                  end: pictureFirst ? null : 0,
                  top: AppSpacing.sm,
                  bottom: 0,
                  width: width,
                  child: picture,
                ),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: roomy ? height : 112),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    roomy && pictureFirst
                        ? width + AppSpacing.sm
                        : AppSpacing.lg,
                    AppSpacing.md,
                    roomy && !pictureFirst ? width : AppSpacing.md,
                    AppSpacing.md,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    heightFactor: 1,
                    child: child,
                  ),
                ),
              ),
              if (onTap != null)
                PositionedDirectional(
                  end: AppSpacing.sm,
                  top: AppSpacing.sm,
                  child: Icon(
                    AppIcons.forward,
                    color: context.colors.textSecondary,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class StreakCard extends StatelessWidget {
  const StreakCard({
    required this.days,
    required this.message,
    this.character,
    this.onTap,
    super.key,
  });

  final int days;
  final String message;

  /// The user's own character, instead of the boy from the board.
  final Widget? character;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      NightScope(child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final c = context.colors;
    return _PictureCard(
      color: c.streakSurface,
      picture:
          character ??
          const AppArtwork(
            AppArt.boyWriting,
            alignment: AlignmentDirectional.bottomEnd,
          ),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppArtwork(AppArt.flame, height: 96),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppLocalizations.of(context).streakDays(days),
                  style: context.text.headlineSmall?.copyWith(
                    color: c.nightAccents ? c.textPrimary : c.streak,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(message, style: context.text.bodyMedium),
              ],
            ),
          ),
        ],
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
    this.character,
    this.onTap,
    super.key,
  });

  final int level;
  final int xp;
  final String? title;

  /// Null until the points for each level are decided (D-19).
  final int? xpGoal;

  /// The user's own character, instead of the boy from the board.
  final Widget? character;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _PictureCard(
      color: context.colors.levelSurface,
      picture: character ?? const AppArtwork(AppArt.boyCelebrating),
      pictureFirst: true,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.levelNumber(level),
                  style: context.text.headlineSmall,
                ),
                if (title != null) Text(title!, style: context.text.bodyMedium),
                const SizedBox(height: AppSpacing.sm),
                if (xpGoal case final goal?) ...[
                  AppProgressBar(current: xp, goal: goal),
                  const SizedBox(height: AppSpacing.sm),
                ],
                Text(
                  xpGoal == null
                      ? l10n.xpTotal(xp)
                      : l10n.xpProgress(xp, xpGoal!),
                  style: context.text.labelMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A finished item, such as "1 entry logged".
class DoneRow extends StatelessWidget {
  const DoneRow({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) => AppCard(
    color: context.colors.successSurface,
    child: Row(
      children: [
        Expanded(child: Text(label, style: context.text.titleMedium)),
        const SizedBox(width: AppSpacing.md),
        Icon(
          AppIcons.done,
          color: context.colors.success,
          semanticLabel: AppLocalizations.of(context).stateDone,
        ),
      ],
    ),
  );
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
