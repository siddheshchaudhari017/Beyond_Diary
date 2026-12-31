import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows the signed-in user's details, or that they are loading or failed.
class ProfileView extends ConsumerWidget {
  const ProfileView({required this.builder, super.key});

  final Widget Function(BuildContext context, Profile profile) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(profileProvider)) {
      AsyncValue(:final value?) => builder(context, value),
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
    };
  }
}
