import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/async_view.dart';
import 'package:beyond_diary/features/progress/progress.dart';
import 'package:beyond_diary/features/progress/progress_views.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class StreakPage extends ConsumerWidget {
  const StreakPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final streak = ref.watch(streakProvider);
    final badges = ref.watch(achievementsProvider);
    if ((streak.value, badges.value) case (final now?, final items?)) {
      return StreakView(
        days: now.days,
        best: now.best,
        week: now.week,
        rewards: [
          for (final item in items)
            if (!item.unlocked) item,
        ].take(2).toList(),
        onAll: () => context.push(AppRoutes.achievements),
      );
    }
    return AppPage(
      title: l10n.streakTitle,
      children: [
        AsyncView<Object>(
          value: streak.hasError ? streak : badges,
          errorTitle: l10n.progressLoadError,
          onRetry: () => Future.wait([
            ref.refresh(streakProvider.future),
            ref.refresh(achievementsProvider.future),
          ]),
          builder: (_, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class AchievementsPage extends ConsumerWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final badges = ref.watch(achievementsProvider);
    if (badges.value case final items?) {
      return AchievementsView(achievements: items);
    }
    return AppPage(
      title: l10n.achievementsTitle,
      children: [
        AsyncView(
          value: badges,
          errorTitle: l10n.progressLoadError,
          onRetry: () => ref.refresh(achievementsProvider.future),
          builder: (_, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}
