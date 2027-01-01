import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_confirm.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/design/components/async_view.dart';
import 'package:beyond_diary/core/design/components/entry_card.dart';
import 'package:beyond_diary/core/design/error_text.dart';
import 'package:beyond_diary/core/device/device_files.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:beyond_diary/features/magical/magical.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a card with a date that opens the calendar.
class _DateCard extends StatelessWidget {
  const _DateCard({
    required this.label,
    required this.text,
    required this.onTap,
  });

  final String label;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      IconCard(icon: AppIcons.calendar, title: label, body: text, onTap: onTap);
}

class TimeMachinePage extends ConsumerStatefulWidget {
  const TimeMachinePage({super.key});

  @override
  ConsumerState<TimeMachinePage> createState() => _TimeMachinePageState();
}

class _TimeMachinePageState extends ConsumerState<TimeMachinePage> {
  DateTime _day = DateTime.now();

  Future<void> _choose() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year, 12, 31),
    );
    if (day != null) setState(() => _day = day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final provider = timeMachineProvider((month: _day.month, day: _day.day));
    final past = ref.watch(provider).value?.lastOrNull?.feeling;
    return AppPage(
      title: l10n.timeMachineTitle,
      children: [
        // Travels back and feels what was felt on that day.
        UserAvatar(
          action: past == null ? AvatarAction.think : actionOf(past),
          feeling: past ?? Feeling.reflective,
          height: 200,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.timeMachineBody, style: context.text.bodyLarge),
        const SizedBox(height: AppSpacing.lg),
        _DateCard(
          label: l10n.timeMachineDay,
          text: DateFormat.MMMMd(locale).format(_day),
          onTap: _choose,
        ),
        AsyncView(
          value: ref.watch(provider),
          errorTitle: l10n.journalLoadError,
          onRetry: () => ref.refresh(provider.future),
          builder: (_, days) => days.isEmpty
              ? AppStatusView.empty(
                  icon: AppIcons.history,
                  title: l10n.timeMachineEmpty,
                  body: l10n.timeMachineEmptyBody,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, day) in days.indexed) ...[
                      if (index == 0 || days[index - 1].year != day.year)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: AppSpacing.xl,
                            bottom: AppSpacing.md,
                          ),
                          child: Semantics(
                            header: true,
                            child: Text(
                              '${day.year}',
                              style: context.text.titleLarge,
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: EntryCard(
                          date: day.date,
                          title: day.snippet,
                          mood: day.feeling?.mood,
                          onTap: () =>
                              context.push(AppRoutes.entry(day.entryId)),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class LettersPage extends ConsumerWidget {
  const LettersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    String day(DateTime date) => DateFormat.yMMMMd(locale).format(date);

    Future<void> open(Letter letter) async {
      if (!letter.ready) {
        final sure = await confirm(
          context,
          title: l10n.letterEarlyTitle,
          body: l10n.letterEarlyBody(day(letter.opensOn!)),
          action: l10n.letterEarlyOpen,
        );
        if (!sure || !context.mounted) return;
      }
      await context.push(AppRoutes.letter(letter.id));
    }

    final waiting = ref.watch(lettersProvider).value ?? const <Letter>[];
    return AppPage(
      title: l10n.lettersTitle,
      action: AppButton(
        label: l10n.letterWrite,
        onPressed: () {
          context.push(AppRoutes.letterNew);
          return null;
        },
      ),
      children: [
        UserAvatar(
          action: AvatarAction.hug,
          // Happy when a letter can be opened.
          feeling: waiting.any((letter) => letter.ready)
              ? Feeling.happy
              : Feeling.grateful,
          height: 200,
        ),
        const SizedBox(height: AppSpacing.lg),
        AsyncView(
          value: ref.watch(lettersProvider),
          errorTitle: l10n.lettersLoadError,
          onRetry: () => ref.refresh(lettersProvider.future),
          builder: (_, letters) => letters.isEmpty
              ? AppStatusView.empty(
                  icon: AppIcons.letter,
                  title: l10n.lettersEmpty,
                  body: l10n.lettersEmptyBody,
                )
              : Column(
                  children: [
                    for (final letter in letters)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: IconCard(
                          icon: letter.ready
                              ? AppIcons.letter
                              : AppIcons.locked,
                          title: letter.ready
                              ? l10n.letterReady
                              : l10n.letterOpens(day(letter.opensOn!)),
                          body: l10n.letterWritten(day(letter.written)),
                          color: letter.ready
                              ? context.colors.successSurface
                              : null,
                          onTap: () => open(letter),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class LetterPage extends ConsumerWidget {
  const LetterPage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppPage(
      title: l10n.letterTitle,
      actions: [
        AppIconButton(
          icon: AppIcons.delete,
          label: l10n.actionDelete,
          onPressed: () async {
            final sure = await confirm(
              context,
              title: l10n.letterDeleteTitle,
              body: l10n.letterDeleteBody,
              action: l10n.actionDelete,
            );
            if (!sure) return;
            try {
              await ref.read(magicalProvider).deleteLetter(id);
              if (context.mounted) leave(context, AppRoutes.letters);
            } on ApiException catch (error) {
              if (context.mounted) {
                showAppMessage(context, errorText(l10n, error));
              }
            }
          },
        ),
      ],
      children: [
        const UserAvatar(
          action: AvatarAction.comfort,
          feeling: Feeling.grateful,
          height: 180,
        ),
        const SizedBox(height: AppSpacing.md),
        AsyncView(
          value: ref.watch(letterProvider(id)),
          errorTitle: l10n.letterLoadError,
          onRetry: () => ref.refresh(letterProvider(id).future),
          builder: (_, letter) => AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.letterWritten(
                    DateFormat.yMMMMd(locale).format(letter.written),
                  ),
                  style: context.text.titleSmall?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SelectableText(
                  letter.body!,
                  style: context.text.bodyLarge?.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class WriteLetterPage extends ConsumerStatefulWidget {
  const WriteLetterPage({super.key});

  @override
  ConsumerState<WriteLetterPage> createState() => _WriteLetterPageState();
}

class _WriteLetterPageState extends ConsumerState<WriteLetterPage> {
  final _text = TextEditingController();
  late DateTime _opens;
  String? _error;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _opens = DateTime(today.year + 1, today.month, today.day);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final today = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _opens,
      firstDate: DateTime(today.year, today.month, today.day + 1),
      lastDate: DateTime(today.year + 50, 12, 31),
    );
    if (day != null) setState(() => _opens = day);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final body = _text.text.trim();
    if (body.isEmpty) {
      setState(() => _error = l10n.writeEmpty);
      return;
    }
    setState(() => _error = null);
    try {
      await ref.read(magicalProvider).writeLetter(body, _opens);
      if (!mounted) return;
      showAppMessage(context, l10n.letterSealed);
      leave(context, AppRoutes.letters);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(
        () => _error = errorText(l10n, error, {
          ApiException.invalid: l10n.letterFuture,
        }),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppPage(
      title: l10n.letterWrite,
      children: [
        const UserAvatar(action: AvatarAction.hug, height: 150),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: l10n.letterField,
          controller: _text,
          autofocus: true,
          minLines: 8,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          inputFormatters: [LengthLimitingTextInputFormatter(10000)],
        ),
        const SizedBox(height: AppSpacing.lg),
        _DateCard(
          label: l10n.letterDate,
          text: DateFormat.yMMMMd(locale).format(_opens),
          onTap: _choose,
        ),
        const SizedBox(height: AppSpacing.xl),
        if (_error case final error?) ...[
          AppErrorNotice(error),
          const SizedBox(height: AppSpacing.md),
        ],
        AppButton(label: l10n.letterSeal, onPressed: _save),
      ],
    );
  }
}

/// Choosing entries to send to someone. Nothing leaves without a tap on Share
/// and a choice in the phone's own share sheet.
class ShareHighlightsPage extends ConsumerStatefulWidget {
  const ShareHighlightsPage({super.key});

  @override
  ConsumerState<ShareHighlightsPage> createState() =>
      _ShareHighlightsPageState();
}

class _ShareHighlightsPageState extends ConsumerState<ShareHighlightsPage> {
  static const _most = 10;
  final _chosen = <String>{};

  void _toggle(String id) {
    if (!_chosen.contains(id) && _chosen.length == _most) {
      showAppMessage(context, AppLocalizations.of(context).shareLimit(_most));
      return;
    }
    setState(() => _chosen.contains(id) ? _chosen.remove(id) : _chosen.add(id));
  }

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    try {
      final lines = await ref.read(magicalProvider).highlights(_chosen);
      await ref
          .read(deviceFilesProvider)
          .shareText(
            [
              for (final line in lines)
                '${DateFormat.yMMMMd(locale).format(line.date)}\n${line.text}',
            ].join('\n\n'),
          );
    } on Object catch (error) {
      if (mounted) showAppMessage(context, errorText(l10n, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final provider = journalProvider(false);
    final loaded = ref.watch(provider);
    final entries = loaded.value?.entries ?? const [];
    return AppPage(
      title: l10n.shareTitle,
      onNearEnd: () {
        if (loaded.value?.error == null) ref.read(provider.notifier).loadMore();
      },
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final chosen = _chosen.contains(entry.id);
        return Semantics(
          checked: chosen,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              chosen ? AppIcons.chosen : AppIcons.notChosen,
              color: chosen
                  ? context.colors.brandText
                  : context.colors.textSecondary,
            ),
            title: Text(
              entry.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyLarge,
            ),
            subtitle: Text(
              DateFormat.yMMMMd(locale).format(entry.date),
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            onTap: () => _toggle(entry.id),
          ),
        );
      },
      children: [
        Text(l10n.shareBody, style: context.text.bodyLarge),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: l10n.shareAction(_chosen.length),
          icon: AppIcons.share,
          onPressed: _chosen.isEmpty ? null : _share,
        ),
        const SizedBox(height: AppSpacing.lg),
        if (entries.isEmpty)
          AsyncView(
            value: loaded,
            errorTitle: l10n.journalLoadError,
            onRetry: () => ref.refresh(provider.future),
            builder: (_, _) => AppStatusView.empty(
              art: AppArt.openBook,
              title: l10n.journalEmptyTitle,
              body: l10n.journalEmptyBody,
            ),
          ),
      ],
    );
  }
}
