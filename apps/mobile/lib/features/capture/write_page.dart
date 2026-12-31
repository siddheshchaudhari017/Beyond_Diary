import 'dart:async';

import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/features/capture/capture.dart';
import 'package:beyond_diary/features/capture/capture_page.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Typing an entry. Every change is kept on this device.
class WritePage extends ConsumerWidget {
  const WritePage({this.prompt, super.key});

  /// The guided question that was tapped.
  final Prompt? prompt;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      // The saved words must be there before the fields are made.
      switch (ref.watch(draftProvider)) {
        AsyncValue(:final value?) => _WriteForm(value, prompt),
        _ => const Scaffold(body: AppStatusView.loading()),
      };
}

class _WriteForm extends ConsumerStatefulWidget {
  const _WriteForm(this.draft, this.prompt);

  final Draft draft;
  final Prompt? prompt;

  @override
  ConsumerState<_WriteForm> createState() => _WriteFormState();
}

class _WriteFormState extends ConsumerState<_WriteForm>
    with WidgetsBindingObserver {
  late final _text = TextEditingController(text: widget.draft.text);
  late final _answers = {
    for (final prompt in Prompt.values)
      prompt: TextEditingController(text: widget.draft.answers[prompt]),
  };
  late final _open = {
    ?widget.prompt,
    for (final entry in widget.draft.answers.entries)
      if (entry.value.isNotEmpty) entry.key,
  };
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    for (final controller in [_text, ..._answers.values]) {
      controller.addListener(_changed);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      unawaited(ref.read(draftProvider.notifier).keep());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final controller in [_text, ..._answers.values]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _changed() {
    ref
        .read(draftProvider.notifier)
        .write(
          text: _text.text,
          answers: {
            for (final entry in _answers.entries)
              if (entry.value.text.isNotEmpty) entry.key: entry.value.text,
          },
        );
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _preview() async {
    final l10n = AppLocalizations.of(context);
    final drafts = ref.read(draftProvider.notifier);
    if ([_text, ..._answers.values].every((c) => c.text.trim().isEmpty)) {
      setState(() => _error = l10n.writeEmpty);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    // Typed words replace an earlier recording that was not saved.
    await drafts.dropVoice();
    if (mounted) unawaited(context.push(AppRoutes.capturePreview));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      actions: const [],
      action: AppButton(label: l10n.writePreview, onPressed: _preview),
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.writeTitle,
            style: context.text.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppTextField(
          label: l10n.writeField,
          controller: _text,
          errorText: _error,
          autofocus: widget.prompt == null,
          minLines: 6,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          // The server's limits.
          inputFormatters: [LengthLimitingTextInputFormatter(10000)],
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final MapEntry(key: prompt, value: controller) in _answers.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _open.contains(prompt)
                ? AppTextField(
                    label: prompt.label(l10n),
                    controller: controller,
                    autofocus: prompt == widget.prompt,
                    minLines: 2,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    inputFormatters: [LengthLimitingTextInputFormatter(2000)],
                  )
                : AppButton(
                    label: prompt.label(l10n),
                    icon: AppIcons.add,
                    style: AppButtonStyle.tonal,
                    onPressed: () {
                      setState(() => _open.add(prompt));
                      return null;
                    },
                  ),
          ),
        Text(
          l10n.writeSaved,
          style: context.text.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
