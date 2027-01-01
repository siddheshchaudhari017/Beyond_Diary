import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/async_view.dart';
import 'package:beyond_diary/core/design/components/motion.dart';
import 'package:beyond_diary/core/design/error_text.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/book/book.dart';
import 'package:beyond_diary/features/premium/premium.dart';
import 'package:beyond_diary/features/premium/premium_card.dart';
import 'package:beyond_diary/features/premium/story_book.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Saving the book as a file. Reading it in the app is free.
class PremiumPage extends ConsumerWidget {
  const PremiumPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final plan = ref.watch(entitlementProvider);
    return AppPage(
      title: l10n.premiumTitle,
      children: [
        const _BookStage(),
        const SizedBox(height: AppSpacing.lg),
        AsyncView(
          value: plan,
          errorTitle: l10n.premiumLoadError,
          onRetry: () => ref.refresh(entitlementProvider.future),
          builder: (_, plan) => plan.premium ? _Owner(plan) : _Offer(plan),
        ),
      ],
    );
  }
}

/// The user's own book. It opens while the file is being made and closes with
/// a finished cover when the file is there.
class _BookStage extends ConsumerWidget {
  const _BookStage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final format = DateFormat.yMMMM(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final chapters = ref.watch(chaptersProvider).value ?? const [];
    final file = ref.watch(exportProvider(ExportKind.book));
    final ready = file.value != null && !file.isLoading;
    return PremiumPanel(
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: StoryBook(
              title: l10n.bookCoverTitle,
              author: ref.watch(profileProvider).value?.name ?? '',
              months: {
                for (final chapter in [
                  ...chapters.take(1),
                  if (chapters.isNotEmpty) chapters.last,
                ])
                  format.format(chapter.month),
              }.join(' – '),
              state: file.isLoading
                  ? StoryBookState.making
                  : ready
                  ? StoryBookState.ready
                  : StoryBookState.waiting,
            ),
          ),
          const PositionedDirectional(
            top: AppSpacing.lg,
            end: AppSpacing.lg,
            child: PremiumBadge(),
          ),
          if (ready) const Positioned.fill(child: Confetti()),
        ],
      ),
    );
  }
}

class _Owner extends StatelessWidget {
  const _Owner(this.plan);

  final Entitlement plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IconCard(
          icon: AppIcons.premium,
          title: l10n.premiumActive,
          body: switch (plan.expiresAt) {
            final day? => l10n.premiumUntil(
              DateFormat.yMMMMd(locale).format(day),
            ),
            null => l10n.premiumForever,
          },
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(l10n.bookFileTitle, style: context.text.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.bookFileBody, style: context.text.bodyLarge),
        const SizedBox(height: AppSpacing.lg),
        ExportButton(ExportKind.book, label: l10n.bookFileMake),
      ],
    );
  }
}

class _Offer extends ConsumerStatefulWidget {
  const _Offer(this.plan);

  final Entitlement plan;

  @override
  ConsumerState<_Offer> createState() => _OfferState();
}

class _OfferState extends ConsumerState<_Offer> {
  String? _error;

  Future<void> _buy() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _error = null);
    try {
      await ref.read(entitlementProvider.notifier).buyTest();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(
        () => _error = errorText(l10n, error, {
          ApiException.conflict: l10n.premiumOtherAccount,
          ApiException.unavailable: l10n.premiumSoon,
        }),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canBuy = widget.plan.available && widget.plan.test;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.premiumOffer,
          style: context.text.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final line in [
          l10n.premiumPointFile,
          l10n.premiumPointPhotos,
          l10n.premiumPointPrint,
          l10n.premiumPointAvatar,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(
              children: [
                Icon(AppIcons.done, color: context.colors.success),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(line, style: context.text.bodyLarge)),
              ],
            ),
          ),
        Text(
          l10n.premiumFree,
          style: context.text.titleSmall?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (_error case final error?) ...[
          AppErrorNotice(error),
          const SizedBox(height: AppSpacing.md),
        ],
        if (canBuy) ...[
          AppButton(label: l10n.premiumTestBuy, onPressed: _buy),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.premiumTestNote,
            textAlign: TextAlign.center,
            style: context.text.titleSmall?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ] else
          IconCard(
            icon: AppIcons.reminder,
            title: l10n.premiumSoon,
            body: l10n.premiumSoonBody,
          ),
      ],
    );
  }
}

/// Makes a file, says how it is going and then offers to save it.
class ExportButton extends ConsumerWidget {
  const ExportButton(this.kind, {required this.label, super.key});

  final ExportKind kind;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final file = ref.watch(exportProvider(kind));
    final export = ref.read(exportProvider(kind).notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (file.hasError && !file.isLoading) ...[
          AppErrorNotice(
            errorText(l10n, file.error, {
              ApiException.premiumRequired: l10n.premiumNeeded,
              ApiException.unknown: l10n.exportFailed,
            }),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (file.value != null && !file.isLoading) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              kind == ExportKind.book ? l10n.bookReady : l10n.exportReady,
              textAlign: TextAlign.center,
              style: context.text.titleMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.exportSave,
            icon: AppIcons.download,
            onPressed: () async {
              try {
                await export.save();
              } on Object {
                if (context.mounted) {
                  showAppMessage(context, l10n.exportSaveFailed);
                }
              }
            },
          ),
        ] else ...[
          AppButton(
            label: label,
            loading: file.isLoading,
            onPressed: export.make,
          ),
          if (file.isLoading) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              kind == ExportKind.book ? l10n.bookWorking : l10n.exportWorking,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium,
            ),
          ],
        ],
      ],
    );
  }
}

/// A copy of everything, free for everyone.
class ExportDataPage extends StatelessWidget {
  const ExportDataPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.dataTitle,
      children: [
        Text(l10n.dataBody, style: context.text.bodyLarge),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.dataWarning,
          style: context.text.titleSmall?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        ExportButton(ExportKind.data, label: l10n.dataMake),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.dataBook,
          style: AppButtonStyle.text,
          onPressed: () {
            context.push(AppRoutes.premium);
            return null;
          },
        ),
      ],
    );
  }
}
