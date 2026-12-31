import 'package:beyond_diary/core/design/components/async_view.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows the signed-in user's details, or that they are loading or failed.
class ProfileView extends ConsumerWidget {
  const ProfileView({required this.builder, super.key});

  final Widget Function(BuildContext context, Profile profile) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    value: ref.watch(profileProvider),
    errorTitle: AppLocalizations.of(context).profileLoadError,
    onRetry: () => ref.refresh(profileProvider.future),
    builder: builder,
  );
}
