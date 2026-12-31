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

/// A card with a picture standing on its lower edge, as on board screen 3.
class _PictureCard extends StatelessWidget {
  const _PictureCard({
    required this.color,
    required this.art,
    required this.onTap,
    required this.child,
  });

  static const _height = 164.0;

  final Color color;
  final AppArt? art;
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
      child: Stack(
        children: [
          if (art != null && roomy)
            PositionedDirectional(
              end: 0,
              top: AppSpacing.sm,
              bottom: 0,
              child: AppArtwork(
                art!,
                width: 132,
                alignment: AlignmentDirectional.bottomEnd,
              ),
            ),
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: roomy ? _height : 112),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.lg,
                art != null && roomy ? 136 : AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
    return _PictureCard(
      color: c.streakSurface,
      // Board 1 draws the boy; board 2 only the flame.
      art: c.nightAccents ? null : AppArt.boyWriting,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppArtwork(AppArt.flame, height: 76),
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
          if (onTap != null) Icon(AppIcons.forward, color: c.textSecondary),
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
    this.onTap,
    super.key,
  });

  final int level;
  final int xp;
  final String? title;

  /// Null until the points for each level are decided (D-19).
  final int? xpGoal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Large text needs the whole width.
    final picture = MediaQuery.textScalerOf(context).scale(1) < 1.5;
    return _PictureCard(
      color: context.colors.levelSurface,
      art: null,
      onTap: onTap,
      child: Row(
        children: [
          if (picture) ...[
            const AppArtwork(AppArt.boyCelebrating, height: 140, width: 140),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.levelNumber(level), style: context.text.titleMedium),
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
          if (onTap != null)
            Icon(AppIcons.forward, color: context.colors.textSecondary),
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
