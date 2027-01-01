import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_confirm.dart';
import 'package:beyond_diary/core/design/components/app_images.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/design/components/async_view.dart';
import 'package:beyond_diary/core/design/error_text.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/capture/capture_views.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// One saved entry. Not drawn on the boards; built from their components.
class EntryPage extends ConsumerWidget {
  const EntryPage(this.id, {super.key});

  final String id;

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(DiaryEditor editor) work,
  ) async {
    try {
      await work(ref.read(diaryEditorProvider));
    } on ApiException catch (error) {
      if (!context.mounted) return;
      showAppMessage(context, errorText(AppLocalizations.of(context), error));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final sure = await confirm(
      context,
      title: l10n.entryDeleteTitle,
      body: l10n.entryDeleteBody,
      action: l10n.actionDelete,
    );
    if (!sure || !context.mounted) return;
    await _change(context, ref, (editor) async {
      await editor.delete(id);
      if (!context.mounted) return;
      showAppMessage(context, l10n.entryDeleted);
      leave(context, AppRoutes.journal);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(entryProvider(id));
    final entry = loaded.value;
    return AppPage(
      title: l10n.entryTitle,
      actions: [
        if (entry != null) ...[
          AppIconButton(
            icon: entry.bookmarked ? AppIcons.starSelected : AppIcons.star,
            label: entry.bookmarked
                ? l10n.actionUnbookmark
                : l10n.actionBookmark,
            selected: entry.bookmarked,
            onPressed: () {
              unawaited(HapticFeedback.selectionClick());
              unawaited(
                _change(
                  context,
                  ref,
                  (editor) =>
                      editor.change(id, {'isBookmarked': !entry.bookmarked}),
                ),
              );
            },
          ),
          AppIconButton(
            icon: AppIcons.edit,
            label: l10n.actionEdit,
            onPressed: () => context.push(AppRoutes.entryEdit(id)),
          ),
          AppIconButton(
            icon: AppIcons.delete,
            label: l10n.actionDelete,
            onPressed: () => _delete(context, ref),
          ),
        ],
      ],
      children: [
        AsyncView(
          value: loaded,
          errorTitle: l10n.entryLoadError,
          onRetry: () => ref.refresh(entryProvider(id).future),
          builder: (_, entry) => _EntryDetails(entry),
        ),
      ],
    );
  }
}

class _EntryDetails extends StatelessWidget {
  const _EntryDetails(this.entry);

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          DateFormat.yMMMMEEEEd(locale).format(entry.date),
          style: context.text.titleSmall?.copyWith(color: c.brandText),
        ),
        const SizedBox(height: AppSpacing.md),
        if (entry.feeling != null || entry.category != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (entry.feeling case final feeling?)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(child: MoodFace.of(feeling, size: 44)),
                      const SizedBox(width: AppSpacing.sm),
                      Text(feeling.label(l10n), style: context.text.titleSmall),
                    ],
                  ),
                if (entry.category case final category?)
                  AppTag(category.label(l10n)),
              ],
            ),
          ),
        SelectableText(entry.text, style: context.text.bodyLarge),
        const SizedBox(height: AppSpacing.xl),
        for (final (i, url) in entry.photos.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Semantics(
              button: true,
              child: GestureDetector(
                onTap: () => _showPhoto(context, url, l10n.photoLabel(i + 1)),
                child: AppImage(
                  image: NetworkImage(url),
                  description: l10n.photoLabel(i + 1),
                ),
              ),
            ),
          ),
        if (entry.audioUrl case final url?) ...[
          _VoicePlayer(url),
          const SizedBox(height: AppSpacing.md),
        ],
        OriginalWords(entry.original),
      ],
    );
  }

  Future<void> _showPhoto(BuildContext context, String url, String label) =>
      showDialog<void>(
        context: context,
        useSafeArea: false,
        builder: (context) => Dialog.fullscreen(
          backgroundColor: AppColors.dark.background,
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  child: Image.network(url, semanticLabel: label),
                ),
              ),
              SafeArea(
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: AppLocalizations.of(context).actionClose,
                  color: AppColors.dark.textPrimary,
                  icon: const Icon(AppIcons.close),
                ),
              ),
            ],
          ),
        ),
      );
}

/// Plays the original recording. The link works for a few minutes, so it is
/// opened only when the user asks.
class _VoicePlayer extends StatefulWidget {
  const _VoicePlayer(this.url);

  final String url;

  @override
  State<_VoicePlayer> createState() => _VoicePlayerState();
}

class _VoicePlayerState extends State<_VoicePlayer> {
  AudioPlayer? _player;
  bool _playing = false;
  bool _failed = false;
  Duration _position = Duration.zero;
  Duration? _length;

  Future<void> _toggle() async {
    try {
      if (_playing) return await _player?.pause();
      if (_player case final player?) return await player.resume();
      final player = _player = AudioPlayer();
      player.onPlayerStateChanged.listen((state) {
        if (mounted) setState(() => _playing = state == PlayerState.playing);
      });
      player.onPositionChanged.listen((position) {
        if (mounted) setState(() => _position = position);
      });
      player.onDurationChanged.listen((length) {
        if (mounted) setState(() => _length = length);
      });
      player.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _position = Duration.zero);
      });
      await player.setReleaseMode(ReleaseMode.stop);
      await player.play(UrlSource(widget.url));
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    unawaited(_player?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_failed) return AppErrorNotice(l10n.entryVoiceError);
    final length = _length;
    return AppCard(
      onTap: _toggle,
      child: Row(
        children: [
          Icon(
            _playing ? AppIcons.pause : AppIcons.play,
            size: 32,
            color: context.colors.brandText,
            semanticLabel: _playing ? l10n.entryPause : l10n.entryPlay,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.entryVoice, style: context.text.titleSmall),
                if (length != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: length.inMilliseconds == 0
                          ? 0
                          : (_position.inMilliseconds / length.inMilliseconds)
                                .clamp(0, 1),
                      borderRadius: AppRadii.pill,
                      color: context.colors.brandText,
                      backgroundColor: context.colors.surfaceMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (length != null) ...[
            const SizedBox(width: AppSpacing.md),
            Text(
              clock(_playing ? _position : length),
              style: context.text.labelMedium,
            ),
          ],
        ],
      ),
    );
  }
}

class EditEntryPage extends ConsumerWidget {
  const EditEntryPage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.entryEdit,
      children: [
        AsyncView(
          value: ref.watch(entryProvider(id)),
          errorTitle: l10n.entryLoadError,
          onRetry: () => ref.refresh(entryProvider(id).future),
          builder: (_, entry) => _EditEntryForm(entry),
        ),
      ],
    );
  }
}

class _EditEntryForm extends ConsumerStatefulWidget {
  const _EditEntryForm(this.entry);

  final Entry entry;

  @override
  ConsumerState<_EditEntryForm> createState() => _EditEntryFormState();
}

class _EditEntryFormState extends ConsumerState<_EditEntryForm> {
  late final _text = TextEditingController(text: widget.entry.text);
  late Feeling? _feeling = widget.entry.feeling;
  late Category? _category = widget.entry.category;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final text = _text.text.trim();
    if (text.isEmpty) {
      setState(() => _error = l10n.writeEmpty);
      return;
    }
    setState(() => _error = null);
    try {
      await ref.read(diaryEditorProvider).change(widget.entry.id, {
        // The server treats a sent text as a change to the story.
        if (text != widget.entry.text) 'refinedText': text,
        'mood': _feeling?.name,
        'category': _category?.name,
      });
      if (!mounted) return;
      showAppMessage(context, l10n.entryUpdated);
      leave(context, AppRoutes.journal);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = errorText(l10n, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.previewText,
          controller: _text,
          minLines: 4,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          inputFormatters: [LengthLimitingTextInputFormatter(20000)],
        ),
        EntryChoices(
          feeling: _feeling,
          category: _category,
          onFeeling: (value) => setState(() => _feeling = value),
          onCategory: (value) => setState(() => _category = value),
        ),
        const SizedBox(height: AppSpacing.md),
        OriginalWords(widget.entry.original),
        const SizedBox(height: AppSpacing.xl),
        if (_error != null) ...[
          AppErrorNotice(_error!),
          const SizedBox(height: AppSpacing.md),
        ],
        AppButton(label: l10n.saveChanges, onPressed: _save),
      ],
    );
  }
}
