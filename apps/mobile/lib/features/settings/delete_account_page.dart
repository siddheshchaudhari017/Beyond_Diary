import 'dart:async';

import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_confirm.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/error_text.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/features/book/book.dart';
import 'package:beyond_diary/features/capture/capture.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DeleteAccountPage extends ConsumerStatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  ConsumerState<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends ConsumerState<DeleteAccountPage> {
  bool _understood = false;
  bool _deleting = false;
  String? _error;

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final sure = await confirm(
      context,
      title: l10n.deleteConfirmTitle,
      body: l10n.deleteConfirmBody,
      action: l10n.deleteAction,
    );
    if (!sure || !mounted) return;
    setState(() {
      _error = null;
      _deleting = true;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .deleteAccount(
            // Only after the server agreed, and while the account is known.
            forgetOnDevice: () async {
              ref.read(bookPlacesProvider.notifier).forget();
              await ref.read(draftProvider.future);
              await ref.read(draftProvider.notifier).clear();
            },
          );
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = errorText(l10n, error));
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return AppPage(
      title: l10n.deleteTitle,
      children: [
        Text(l10n.deleteBody, style: context.text.bodyLarge),
        const SizedBox(height: AppSpacing.lg),
        for (final line in [
          l10n.deletePointDiary,
          l10n.deletePointBook,
          l10n.deletePointStore,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(AppIcons.error, color: c.error),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(line, style: context.text.bodyLarge)),
              ],
            ),
          ),
        AppButton(
          label: l10n.dataTitle,
          style: AppButtonStyle.secondary,
          onPressed: () {
            context.push(AppRoutes.exportData);
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        CheckboxListTile(
          value: _understood,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l10n.deleteUnderstood, style: context.text.bodyLarge),
          onChanged: (value) => setState(() => _understood = value ?? false),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (_error case final error?) ...[
          AppErrorNotice(error),
          const SizedBox(height: AppSpacing.md),
        ],
        AppButton(
          label: l10n.deleteAction,
          loading: _deleting,
          onPressed: !_understood
              ? null
              : () {
                  unawaited(_delete());
                  return null;
                },
        ),
      ],
    );
  }
}
