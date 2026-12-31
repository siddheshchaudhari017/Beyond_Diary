import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_images.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/features/profile/profile_view.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Board screen 3. The bell opens the reminder settings (D-44). Search joins
/// it when it works, in Sprint 9.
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppAvatar(name: profile.name, image: profile.photo),
            const Spacer(),
            AppIconButton(
              icon: AppIcons.notifications,
              label: l10n.reminderTitle,
              onPressed: () => context.push(AppRoutes.reminder),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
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
        const SizedBox(height: AppSpacing.xl),
        StreakCard(
          days: profile.streak,
          message: profile.streak == 0
              ? l10n.homeStreakStart
              : l10n.homeStreakContinue,
          onTap: () => context.push(AppRoutes.streak),
        ),
        const SizedBox(height: AppSpacing.lg),
        LevelCard(
          level: profile.level,
          xp: profile.xp,
          xpGoal: profile.xpGoal,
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
      ],
    );
  }
}
