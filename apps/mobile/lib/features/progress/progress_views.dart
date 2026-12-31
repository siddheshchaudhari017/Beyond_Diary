import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/motion.dart';
import 'package:beyond_diary/core/design/components/night_scope.dart';
import 'package:beyond_diary/features/progress/living_flame.dart';
import 'package:beyond_diary/features/progress/progress.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Board screen 13.
class StreakView extends StatelessWidget {
  const StreakView({
    required this.days,
    required this.best,
    required this.week,
    required this.rewards,
    required this.onAll,
    super.key,
  });

  final int days;

  /// The longest streak so far.
  final int best;

  /// Monday first: whether each day has an entry.
  final List<bool> week;

  /// The next badges to earn.
  final List<Achievement> rewards;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) =>
      NightScope(child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppPage(
      title: l10n.streakTitle,
      children: [
        LivingFlame(
          height: 300,
          power: days == 0 ? 0 : 0.4 + 0.6 * min(days, 30) / 30,
          label: l10n.flameTouch,
          child: days == 0
              ? null
              : Text(
                  '$days',
                  textScaler: TextScaler.noScaling,
                  style: context.text.headlineLarge?.copyWith(
                    color: AppColors.onGold,
                    fontSize: 44,
                    height: 1,
                  ),
                ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.streakDays(days),
          style: context.text.headlineMedium,
          textAlign: TextAlign.center,
        ),
        Text(
          days == 0 ? l10n.streakStart : l10n.streakPraise,
          style: context.text.bodyLarge,
          textAlign: TextAlign.center,
        ),
        if (best > days)
          Text(
            l10n.streakBest(best),
            style: context.text.bodyMedium?.copyWith(color: c.textSecondary),
            textAlign: TextAlign.center,
          ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            for (final (i, done) in week.indexed)
              Expanded(
                child: AppEntrance(
                  order: i,
                  child: Semantics(
                    label:
                        '${DateFormat.EEEE(locale).format(DateTime(2024, 1, 1 + i))}'
                        ', ${done ? l10n.stateDone : l10n.stateNotDone}',
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        Icon(
                          done ? AppIcons.done : AppIcons.notDone,
                          size: 32,
                          color: done ? c.brandText : c.controlBorder,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          DateFormat.EEEEE(locale)
                              .format(DateTime(2024, 1, 1 + i)),
                          style: context.text.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        AppSection(
          title: l10n.streakRewards,
          children: [
            for (final reward in rewards) _badge(reward),
            AppButton(
              label: l10n.achievementsOpen,
              style: AppButtonStyle.tonal,
              onPressed: () {
                onAll();
                return null;
              },
            ),
          ],
        ),
      ],
    );
  }
}

Widget _badge(Achievement item) => Padding(
  padding: const EdgeInsets.only(bottom: AppSpacing.md),
  child: BadgeRow(
    name: item.name,
    description: item.description,
    current: item.current,
    goal: item.goal,
    unlocked: item.unlocked,
  ),
);

/// Board screen 14.
class AchievementsView extends StatefulWidget {
  const AchievementsView({required this.achievements, super.key});

  final List<Achievement> achievements;

  @override
  State<AchievementsView> createState() => _AchievementsViewState();
}

class _AchievementsViewState extends State<AchievementsView> {
  /// Null shows all.
  bool? _unlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.achievementsTitle,
      children: [
        AppChoiceChips<bool?>(
          options: {
            null: l10n.filterAll,
            true: l10n.stateUnlocked,
            false: l10n.stateLocked,
          },
          selected: _unlocked,
          onSelected: (value) => setState(() => _unlocked = value),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final item in widget.achievements)
          if (_unlocked == null || _unlocked == item.unlocked)
            AppEntrance(key: ValueKey(item.name), child: _badge(item)),
      ],
    );
  }
}
