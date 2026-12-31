import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_images.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/theme_controller.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/features/profile/profile_view.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Board screen 18. Its other rows arrive with the features they open.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.navProfile,
      children: [
        ProfileView(builder: (_, profile) => _Details(profile)),
        AppSection(
          title: l10n.themeLabel,
          children: [
            AppChoiceChips(
              options: {
                AppThemeChoice.cartoon: l10n.themeCartoon,
                AppThemeChoice.dark: l10n.themeDark,
              },
              selected: ref.watch(themeControllerProvider),
              onSelected: ref.read(themeControllerProvider.notifier).select,
            ),
          ],
        ),
        if (!kReleaseMode) ...[
          const SizedBox(height: AppSpacing.md),
          AppListRow(
            icon: AppIcons.theme,
            label: l10n.openGallery,
            onTap: () => context.push(AppRoutes.gallery),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: l10n.logOutAction,
          icon: AppIcons.logOut,
          style: AppButtonStyle.secondary,
          onPressed: ref.read(authControllerProvider.notifier).logOut,
        ),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details(this.profile);

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    Widget stat(int value, String label) => Expanded(
      child: StatTile(value: '$value', label: label),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: AppAvatar(name: profile.name, size: 88)),
        const SizedBox(height: AppSpacing.md),
        Text(
          profile.name,
          style: context.text.titleLarge,
          textAlign: TextAlign.center,
        ),
        Text(
          profile.email,
          style: context.text.bodyMedium?.copyWith(color: c.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            stat(profile.entries, l10n.statEntries),
            stat(profile.streak, l10n.statStreak),
            stat(profile.milestones, l10n.statMilestones),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        AppCard(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            children: [
              Text(l10n.accountType, style: context.text.titleMedium),
              AppTag(profile.premium ? l10n.accountPremium : l10n.accountFree),
            ],
          ),
        ),
        if (!profile.emailVerified)
          AppListRow(
            icon: AppIcons.email,
            label: l10n.profileConfirmEmail,
            value: l10n.profileEmailPending,
            onTap: () => context.push(AppRoutes.verifyEmail),
          ),
      ],
    );
  }
}
