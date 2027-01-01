import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_confirm.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_picker.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/design/components/async_view.dart';
import 'package:beyond_diary/core/design/components/night_scope.dart';
import 'package:beyond_diary/core/design/error_text.dart';
import 'package:beyond_diary/core/device/device_files.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/book/book.dart';
import 'package:beyond_diary/features/book/page_count.dart';
import 'package:beyond_diary/features/book/reader.dart';
import 'package:beyond_diary/features/book/reading_settings.dart';
import 'package:beyond_diary/features/book/user_book_cover.dart';
import 'package:beyond_diary/features/premium/premium_card.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Board screen 11.
class BookView extends StatelessWidget {
  const BookView({
    required this.facts,
    required this.onRead,
    required this.onSave,
    this.onRefresh,
    super.key,
  });

  final BookFacts facts;
  final VoidCallback onRead;
  final VoidCallback onSave;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) =>
      NightScope(child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.navBook,
      onRefresh: onRefresh,
      children: [
        const UserBookCover(),
        const SizedBox(height: AppSpacing.xl),
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: StatTile(
                  value: '${facts.chapters}',
                  label: l10n.bookChapters,
                ),
              ),
              Expanded(
                child: PageCount(
                  builder: (_, pages, {required failed}) => StatTile(
                    value: switch (pages) {
                      final pages? =>
                        '${pages.values.fold(0, (sum, count) => sum + count)}',
                      // The server's estimate is better than nothing.
                      null => failed ? '${facts.pages}' : '…',
                    },
                    label: l10n.bookPages,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.bookCompletion(facts.completion),
                style: context.text.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppProgressBar(current: facts.completion, goal: 100),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.bookCompletionHint,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (facts.updating) ...[
          const SizedBox(height: AppSpacing.md),
          const _Updating(),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: l10n.bookRead,
          style: AppButtonStyle.gold,
          onPressed: facts.chapters == 0
              ? null
              : () {
                  onRead();
                  return null;
                },
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumCard(
          title: l10n.bookSave,
          body: l10n.premiumSaveBody,
          onTap: facts.chapters == 0 ? null : onSave,
        ),
      ],
    );
  }
}

class _Updating extends StatelessWidget {
  const _Updating();

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox.square(
          dimension: AppSizes.iconSmall,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: context.colors.brandText,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            AppLocalizations.of(context).bookUpdating,
            style: context.text.bodyMedium,
          ),
        ),
      ],
    ),
  );
}

/// The Book tab.
class BookPage extends ConsumerWidget {
  const BookPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final book = ref.watch(bookProvider);
    Future<void> refresh() async {
      try {
        ref
          ..invalidate(chaptersProvider)
          ..invalidate(bookProvider);
        await ref.read(bookProvider.future);
      } on Object {
        // What is already shown stays.
      }
    }

    if (book.value case final facts?
        when facts.chapters > 0 || facts.updating) {
      return BookView(
        facts: facts,
        onRead: () => context.push(AppRoutes.reader),
        onSave: () => context.push(AppRoutes.premium),
        onRefresh: refresh,
      );
    }
    return AppPage(
      title: l10n.navBook,
      onRefresh: refresh,
      children: [
        AsyncView(
          value: book,
          errorTitle: l10n.bookLoadError,
          onRetry: () => ref.refresh(bookProvider.future),
          builder: (_, _) => AppStatusView.empty(
            picture: const UserBookCover(height: 210),
            title: l10n.bookEmptyTitle,
            body: l10n.bookEmptyBody,
            actionLabel: l10n.journalWrite,
            onAction: () {
              context.push(AppRoutes.capture);
              return null;
            },
          ),
        ),
      ],
    );
  }
}

class ReaderPage extends ConsumerStatefulWidget {
  const ReaderPage({super.key});

  @override
  ConsumerState<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends ConsumerState<ReaderPage> {
  late String? _chapter = ref.read(bookPlacesProvider.notifier).last?.chapterId;

  Future<void> _work(Future<void> Function() work, String done) async {
    final l10n = AppLocalizations.of(context);
    try {
      await work();
      if (mounted && done.isNotEmpty) showAppMessage(context, done);
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, errorText(l10n, error));
    }
  }

  Future<void> _more(ChapterInfo chapter) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showAppPicker<_More?>(
      context,
      title: chapter.title,
      options: {
        _More.edit: l10n.chapterEdit,
        _More.share: l10n.actionShare,
        _More.again: l10n.chapterAgain,
        _More.save: l10n.bookSave,
      },
      icons: {
        _More.edit: AppIcons.edit,
        _More.share: AppIcons.share,
        _More.again: AppIcons.again,
        _More.save: AppIcons.premium,
      },
      selected: null,
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case _More.edit:
        await context.push(AppRoutes.chapterEdit(chapter.id));
      case _More.save:
        await context.push(AppRoutes.premium);
      case _More.share:
        final sure = await confirm(
          context,
          title: l10n.chapterShareTitle,
          body: l10n.chapterShareBody,
          action: l10n.actionShare,
        );
        if (!sure) return;
        await _work(() async {
          final text = await ref.read(
            chapterProvider((id: chapter.id, version: chapter.version)).future,
          );
          await ref
              .read(deviceFilesProvider)
              .shareText('${chapter.title}\n\n${text.content}');
        }, '');
      case _More.again:
        final sure = await confirm(
          context,
          title: l10n.chapterAgainTitle,
          body: chapter.edited
              ? l10n.chapterAgainEdited
              : l10n.chapterAgainBody,
          action: l10n.chapterAgain,
        );
        if (!sure) return;
        await _work(
          () => ref.read(bookEditorProvider).writeAgain(chapter.id),
          l10n.chapterAgainStarted,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Keeps asking whether a chapter that is being written is ready.
    ref.watch(bookProvider);
    final chapters = ref.watch(chaptersProvider);
    final places = ref.watch(bookPlacesProvider.notifier);
    if (chapters.value case final list? when list.isNotEmpty) {
      final at = list.indexWhere((chapter) => chapter.id == _chapter);
      // The open chapter and its neighbours, so a turn never has to wait.
      final near = {
        for (final (index, chapter) in list.indexed)
          if ((index - (at < 0 ? 0 : at)).abs() <= 1)
            chapter.id: ref.watch(
              chapterProvider((id: chapter.id, version: chapter.version)),
            ),
      };
      return PageCount(
        builder: (context, pages, {required failed}) => ReaderView(
          chapters: list,
          pages: pages,
          textOf: (chapter) => near[chapter.id] ?? const AsyncLoading(),
          settings: ref.watch(readingSettingsProvider),
          marks: ref.watch(bookPlacesProvider),
          place: places.last,
          onPlace: (place) {
            places.last = place;
            setState(() => _chapter = place.chapterId);
          },
          onMark: (place, end) => places.toggle(
            place,
            same: (mark) =>
                mark.chapterId == place.chapterId &&
                mark.offset >= place.offset &&
                mark.offset < end,
          ),
          onContents: () => showModalBottomSheet<BookPlace>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            backgroundColor: context.colors.surface,
            shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheet),
            builder: (_) => _Contents(list, ref.read(bookPlacesProvider)),
          ),
          onText: () => showModalBottomSheet<void>(
            context: context,
            backgroundColor: context.colors.surface,
            shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheet),
            builder: (_) => const _TextChoices(),
          ),
          onMore: _more,
          onRetry: (chapter) => ref.invalidate(
            chapterProvider((id: chapter.id, version: chapter.version)),
          ),
        ),
      );
    }
    return AppPage(
      title: l10n.navBook,
      children: [
        AsyncView(
          value: chapters,
          errorTitle: l10n.bookLoadError,
          onRetry: () => ref.refresh(chaptersProvider.future),
          builder: (_, _) => AppStatusView.empty(
            picture: const UserAvatar(action: AvatarAction.read, seated: true),
            title: l10n.bookEmptyTitle,
            body: l10n.bookEmptyBody,
          ),
        ),
      ],
    );
  }
}

enum _More { edit, share, again, save }

/// Chapters and bookmarks. Closes with the chosen place.
class _Contents extends StatelessWidget {
  const _Contents(this.chapters, this.marks);

  final List<ChapterInfo> chapters;
  final List<BookPlace> marks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final byId = {for (final chapter in chapters) chapter.id: chapter};
    final known = [
      for (final mark in marks)
        if (byId.containsKey(mark.chapterId)) mark,
    ];
    Widget row(IconData? icon, ChapterInfo chapter, BookPlace place) =>
        AppListRow(
          icon: icon,
          label: '${chapter.number}. ${chapter.title}',
          value: DateFormat.yMMMM(locale).format(chapter.month),
          onTap: () => Navigator.pop(context, place),
        );
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          Semantics(
            header: true,
            child: Text(l10n.readerContents, style: context.text.titleLarge),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final chapter in chapters)
            row(null, chapter, (chapterId: chapter.id, offset: 0)),
          const SizedBox(height: AppSpacing.xl),
          Semantics(
            header: true,
            child: Text(l10n.readerMarks, style: context.text.titleLarge),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (known.isEmpty)
            Text(
              l10n.readerNoMarks,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          for (final mark in known)
            row(AppIcons.bookmarkSelected, byId[mark.chapterId]!, mark),
        ],
      ),
    );
  }
}

class _TextChoices extends ConsumerWidget {
  const _TextChoices();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(readingSettingsProvider);
    final change = ref.read(readingSettingsProvider.notifier);
    final last = ReadingSettingsController.sizes.length - 1;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.readerSize, style: context.text.titleMedium),
            Row(
              children: [
                AppIconButton(
                  icon: AppIcons.smaller,
                  label: l10n.readerSmaller,
                  onPressed: settings.size == 0
                      ? null
                      : () => change.setSize(settings.size - 1),
                ),
                Expanded(
                  child: Slider(
                    value: settings.size.toDouble(),
                    max: last.toDouble(),
                    divisions: last,
                    label: '${settings.size + 1}',
                    activeColor: context.colors.brandText,
                    semanticFormatterCallback: (value) =>
                        '${value.round() + 1}',
                    onChanged: (value) => change.setSize(value.round()),
                  ),
                ),
                AppIconButton(
                  icon: AppIcons.larger,
                  label: l10n.readerLarger,
                  onPressed: settings.size == last
                      ? null
                      : () => change.setSize(settings.size + 1),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.readerColor, style: context.text.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                for (final color in PageColor.values)
                  Semantics(
                    button: true,
                    selected: color == settings.color,
                    child: InkWell(
                      onTap: () => change.setColor(color),
                      borderRadius: AppRadii.medium,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 72,
                          minHeight: AppSizes.touchTarget,
                        ),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: color.paper,
                          borderRadius: AppRadii.medium,
                          border: Border.all(
                            width: color == settings.color ? 3 : 1,
                            color: color == settings.color
                                ? context.colors.brandText
                                : context.colors.controlBorder,
                          ),
                        ),
                        child: Text(
                          color.label(l10n),
                          textAlign: TextAlign.center,
                          style: context.text.titleSmall?.copyWith(
                            color: color.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Changing a chapter's words. From then on it is the user's own.
class EditChapterPage extends ConsumerWidget {
  const EditChapterPage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final chapters = ref.watch(chaptersProvider);
    final chapter = chapters.value?.where((c) => c.id == id).firstOrNull;
    final text = chapter == null
        ? null
        : ref.watch(chapterProvider((id: id, version: chapter.version)));
    return AppPage(
      title: l10n.chapterEdit,
      children: [
        AsyncView(
          value:
              text ??
              (chapters.hasError
                  ? AsyncError<ChapterText>(chapters.error!, StackTrace.empty)
                  : const AsyncLoading<ChapterText>()),
          errorTitle: l10n.chapterLoadError,
          onRetry: () => ref.refresh(chaptersProvider.future),
          builder: (_, text) => _EditChapterForm(chapter!, text.content),
        ),
      ],
    );
  }
}

class _EditChapterForm extends ConsumerStatefulWidget {
  const _EditChapterForm(this.chapter, this.content);

  final ChapterInfo chapter;
  final String content;

  @override
  ConsumerState<_EditChapterForm> createState() => _EditChapterFormState();
}

class _EditChapterFormState extends ConsumerState<_EditChapterForm> {
  late final _title = TextEditingController(text: widget.chapter.title);
  late final _content = TextEditingController(text: widget.content);
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final (title, content) = (_title.text.trim(), _content.text.trim());
    if (title.isEmpty || content.isEmpty) {
      setState(() => _error = l10n.chapterEmpty);
      return;
    }
    setState(() => _error = null);
    try {
      await ref.read(bookEditorProvider).change(widget.chapter.id, {
        'title': title,
        'content': content,
      });
      if (!mounted) return;
      showAppMessage(context, l10n.chapterSaved);
      leave(context, AppRoutes.reader);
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
        Text(
          l10n.chapterEditHint,
          style: context.text.titleSmall?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          label: l10n.chapterTitle,
          controller: _title,
          inputFormatters: [LengthLimitingTextInputFormatter(120)],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          label: l10n.chapterText,
          controller: _content,
          minLines: 10,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          inputFormatters: [LengthLimitingTextInputFormatter(100000)],
        ),
        const SizedBox(height: AppSpacing.xl),
        if (_error != null) ...[
          AppErrorNotice(_error!),
          const SizedBox(height: AppSpacing.md),
        ],
        AppButton(label: l10n.actionSave, onPressed: _save),
      ],
    );
  }
}
