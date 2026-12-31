import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_images.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Who is signed in, and logging out. Statistics and settings from board
/// screens 17 and 18 arrive in Sprint 5.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.navProfile,
      children: [
        switch (ref.watch(profileProvider)) {
          AsyncValue(:final value?) => _Details(value),
          AsyncValue(hasError: true) => AppStatusView.error(
            title: l10n.profileLoadError,
            body: l10n.errorOffline,
            onRetry: () async {
              try {
                ref.invalidate(profileProvider);
                await ref.read(profileProvider.future);
              } on Object {
                // The error view stays on screen.
              }
            },
          ),
          _ => const AppStatusView.loading(),
        },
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppAvatar(name: profile.name, size: 64),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.name, style: context.text.titleLarge),
                  Text(
                    profile.email,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (!profile.emailVerified) ...[
          const SizedBox(height: AppSpacing.lg),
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
