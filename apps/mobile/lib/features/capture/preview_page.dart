import 'dart:async';

import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_confirm.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/error_text.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/capture/capture.dart';
import 'package:beyond_diary/features/capture/capture_views.dart';
import 'package:beyond_diary/features/capture/photo_uploads.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Shows what the server understood. Nothing is in the diary until Save.
class PreviewPage extends ConsumerWidget {
  const PreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preview = ref.watch(previewProvider);
    return switch (preview) {
      AsyncValue(isLoading: true) => _Thinking(
        voice: ref.read(draftProvider).value?.voice != null,
      ),
      AsyncValue(:final value?) => _PreviewForm(value),
      _ => _Failed(preview.error),
    };
  }
}

/// Names the steps while time passes.
class _Thinking extends StatefulWidget {
  const _Thinking({required this.voice});

  final bool voice;

  @override
  State<_Thinking> createState() => _ThinkingState();
}

class _ThinkingState extends State<_Thinking> {
  late int _step = widget.voice ? 0 : 1;
  late final Timer _timer = Timer.periodic(const Duration(seconds: 6), (timer) {
    setState(() => _step++);
    if (_step == 2) timer.cancel();
  });

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ThinkingView(
      message: [
        l10n.thinkingVoice,
        l10n.thinkingText,
        l10n.thinkingAlmost,
      ][_step],
    );
  }
}

class _Failed extends ConsumerWidget {
  const _Failed(this.error);

  final Object? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final voice = ref.watch(draftProvider).value?.voice != null;
    final failure = error;
    final silent = failure is ApiException && failure.fields.contains('audio');
    return AppPage(
      actions: const [],
      children: [
        if (silent)
          AppStatusView.empty(
            icon: AppIcons.microphoneOff,
            title: l10n.previewSilentTitle,
            body: l10n.previewSilentBody,
            actionLabel: l10n.promptSpeak,
            onAction: () {
              context.pushReplacement(AppRoutes.captureVoice);
              return null;
            },
          )
        else
          AppStatusView.error(
            title: l10n.previewFailedTitle,
            body: errorText(l10n, error, {
              if (voice) ApiException.aiUnavailable: l10n.previewVoiceFailed,
            }),
            onRetry: () async => ref.invalidate(previewProvider),
          ),
        if (voice)
          AppButton(
            label: l10n.typeInstead,
            style: AppButtonStyle.text,
            onPressed: () {
              context.pushReplacement(AppRoutes.captureText);
              return null;
            },
          ),
      ],
    );
  }
}

class _PreviewForm extends ConsumerStatefulWidget {
  const _PreviewForm(this.preview);

  final EntryPreview preview;

  @override
  ConsumerState<_PreviewForm> createState() => _PreviewFormState();
}

class _PreviewFormState extends ConsumerState<_PreviewForm> {
  late final _text = TextEditingController(text: widget.preview.text);
  late Feeling? _feeling = widget.preview.feeling;
  late Category? _category = widget.preview.category;
  late bool _milestone = widget.preview.milestone != null;
  final _photos = PhotoUploads();
  bool _bookmarked = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    _photos.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_text.text.trim().isEmpty) {
      setState(() => _error = l10n.writeEmpty);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _error = null);
    try {
      final saved = await ref.read(captureProvider).save({
        'previewId': widget.preview.id,
        'refinedText': _text.text.trim(),
        'mood': _feeling?.name,
        'category': _category?.name,
        'isBookmarked': _bookmarked,
        'isMilestone': _milestone,
        'photoIds': await _photos.ids(),
      });
      unawaited(HapticFeedback.heavyImpact());
      if (mounted) context.go(AppRoutes.captureSaved, extra: saved);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(
        () => _error = errorText(l10n, error, {
          ApiException.notFound: l10n.previewExpired,
        }),
      );
    }
  }

  Future<void> _discard() async {
    final l10n = AppLocalizations.of(context);
    final sure = await confirm(
      context,
      title: l10n.previewDiscardTitle,
      body: l10n.previewDiscardBody,
      action: l10n.previewDiscard,
    );
    if (!sure || !mounted) return;
    await ref.read(draftProvider.notifier).clear();
    if (mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) => EntryPreviewView(
    text: _text,
    original: widget.preview.original,
    fallback: widget.preview.fallback,
    feeling: _feeling,
    category: _category,
    bookmarked: _bookmarked,
    milestone: widget.preview.milestone,
    isMilestone: _milestone,
    photos: PhotoStrip(_photos),
    error: _error,
    onFeeling: (value) => setState(() => _feeling = value),
    onCategory: (value) => setState(() => _category = value),
    onBookmark: (value) => setState(() => _bookmarked = value),
    onMilestone: (value) => setState(() => _milestone = value),
    onSave: _save,
    onDiscard: _discard,
  );
}

/// The celebration after saving. Back leads Home, never to the old preview.
class EntrySavedPage extends StatelessWidget {
  const EntrySavedPage(this.saved, {super.key});

  final SavedEntry? saved;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) context.go(AppRoutes.home);
    },
    child: EntrySavedView(
      xp: saved?.xp,
      streak: saved?.streak ?? 0,
      streakGrew: saved?.streakGrew ?? false,
      newLevel: saved?.newLevel,
      badges: saved?.badges ?? const [],
      onDone: () => context.go(AppRoutes.home),
      onView: saved == null
          ? null
          : () {
              context
                ..go(AppRoutes.journal)
                ..push(AppRoutes.entry(saved!.id));
            },
    ),
  );
}
