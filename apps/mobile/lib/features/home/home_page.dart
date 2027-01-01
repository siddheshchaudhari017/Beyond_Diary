import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/features/profile/profile_view.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Board screen 3. The bell opens the reminder settings (D-44).
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    children: [ProfileView(builder: (_, profile) => _Dashboard(profile))],
  );
}

class _Dashboard extends StatelessWidget {
  const _Dashboard(this.profile);

  final Profile profile;

  /// The user's own character down to the waist. Null without one.
  Widget? _character(AvatarMood mood) => switch (profile.avatar) {
    final avatar? => Align(
      alignment: Alignment.bottomCenter,
      child: AvatarView(
        avatar,
        mood: mood,
        // A tall hat or hair style needs more room.
        part: switch ((avatar[AvatarPart.hat], avatar[AvatarPart.hair])) {
          ('party' || 'crown' || 'beanie', _) => const Rect.fromLTWH(
            -10,
            -36,
            220,
            264,
          ),
          (_, 'bun' || 'space_buns' || 'mohawk' || 'spiky' || 'afro') =>
            const Rect.fromLTWH(-4, -14, 208, 242),
          _ => const Rect.fromLTWH(2, 8, 196, 220),
        },
      ),
    ),
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
        Semantics(
          header: true,
          child: Text(
            l10n.homeGreeting(profile.name.trim().split(RegExp(r'\s+')).first),
            style: context.text.headlineSmall,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.homeInvitation,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        StreakCard(
          days: profile.streak,
          message: profile.streak == 0
              ? l10n.homeStreakStart
              : l10n.homeStreakContinue,
          character: _character(AvatarMood.waving),
          onTap: () => context.push(AppRoutes.streak),
        ),
        const SizedBox(height: AppSpacing.md),
        LevelCard(
          level: profile.level,
          xp: profile.xp,
          xpGoal: profile.xpGoal,
          character: _character(AvatarMood.cheering),
          onTap: () => context.push(AppRoutes.achievements),
        ),
        AppSection(
          title: l10n.homeToday,
          children: [
            if (profile.entriesToday > 0)
              DoneRow(label: l10n.homeLogged(profile.entriesToday))
            else ...[
              Text(
                l10n.homeNothingToday,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.homeWrite,
                onPressed: () {
                  context.push(AppRoutes.capture);
                  return null;
                },
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: l10n.homeJourney,
              style: AppButtonStyle.tonal,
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
