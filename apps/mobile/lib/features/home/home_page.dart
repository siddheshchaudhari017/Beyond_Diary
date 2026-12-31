import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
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

/// Board screen 3. Search, notifications and "Today's progress" join it when
/// they work.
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
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppAvatar(name: profile.name),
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
          art: AppArt.boyWriting,
        ),
        const SizedBox(height: AppSpacing.lg),
        LevelCard(
          level: profile.level,
          xp: profile.xp,
          art: AppArt.boyCelebrating,
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: l10n.homeWrite,
          onPressed: () {
            context.push(AppRoutes.capture);
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.homeJourney,
          style: AppButtonStyle.secondary,
          onPressed: () {
            context.go(AppRoutes.journal);
            return null;
          },
        ),
      ],
    );
  }
}
