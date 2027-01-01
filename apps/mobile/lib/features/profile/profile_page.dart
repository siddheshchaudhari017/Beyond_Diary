import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/features/profile/profile_view.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Board screen 18. Invite friends is not part of the documents.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.navProfile,
      actions: [
        AppIconButton(
          icon: AppIcons.settings,
          label: l10n.settingsTitle,
          onPressed: () => context.push(AppRoutes.settings),
        ),
      ],
      children: [ProfileView(builder: (_, profile) => _Details(profile))],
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
    Widget stat(int value, String label, VoidCallback onTap) => Expanded(
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.medium,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: StatTile(value: '$value', label: label),
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: ProfilePicture(profile, size: 120)),
        const SizedBox(height: AppSpacing.md),
        Text(
          profile.name,
          style: context.text.titleLarge,
          textAlign: TextAlign.center,
        ),
        if (profile.tagline case final tagline?)
          Text(
            tagline,
            style: context.text.bodyLarge,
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
            stat(
              profile.entries,
              l10n.statEntries,
              () => context.go(AppRoutes.journal),
            ),
            stat(
              profile.streak,
              l10n.statStreak,
              () => context.push(AppRoutes.streak),
            ),
            stat(
              profile.milestones,
              l10n.statMilestones,
              () => context.push(AppRoutes.milestones),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        AppCard(
          onTap: () => context.push(AppRoutes.premium),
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
        const SizedBox(height: AppSpacing.md),
        AppListRow(
          icon: AppIcons.edit,
          label: l10n.editProfile,
          onTap: () => context.push(AppRoutes.editProfile),
        ),
        const Divider(),
        AppListRow(
          icon: AppIcons.mood,
          label: profile.avatar == null ? l10n.avatarCreate : l10n.avatarEdit,
          onTap: () => context.push(AppRoutes.avatar),
        ),
        if (!profile.emailVerified) ...[
          const Divider(),
          AppListRow(
            icon: AppIcons.email,
            label: l10n.profileConfirmEmail,
            value: l10n.profileEmailPending,
            onTap: () => context.push(AppRoutes.verifyEmail),
          ),
        ],
      ],
    );
  }
}
