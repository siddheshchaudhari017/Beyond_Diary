import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/components/async_view.dart';
import 'package:beyond_diary/core/design/error_text.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:beyond_diary/features/insights/insights.dart';
import 'package:beyond_diary/features/journal/journal_views.dart';
import 'package:beyond_diary/features/journal/journey_view.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The Journey tab.
class JournalPage extends ConsumerStatefulWidget {
  const JournalPage({super.key});

  @override
  ConsumerState<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends ConsumerState<JournalPage> {
  bool _bookmarksOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = journalProvider(_bookmarksOnly);
    final loaded = ref.watch(provider);
    final pages = loaded.value;
    void bookmarks(bool value) => setState(() => _bookmarksOnly = value);
    void loadMore() => ref.read(provider.notifier).loadMore();
    Future<void> refresh() async {
      try {
        ref.invalidate(provider);
        await ref.read(provider.future);
      } on Object {
        // The entries already shown stay.
      }
    }

    final list = TimelineView(
      entries: pages?.entries ?? const [],
      onEntry: (entry) => context.push(AppRoutes.entry(entry.id)),
      onSearch: () => context.push(AppRoutes.search),
      onCalendar: () => context.push(AppRoutes.calendar),
      bookmarksOnly: _bookmarksOnly,
      onBookmarksOnly: bookmarks,
      onNearEnd: () {
        if (pages?.error == null) loadMore();
      },
      onRefresh: refresh,
      status: pages == null
          ? AsyncView(
              value: loaded,
              errorTitle: l10n.journalLoadError,
              onRetry: () => ref.refresh(provider.future),
              builder: (_, _) => const SizedBox.shrink(),
            )
          : pages.entries.isEmpty
          ? _empty(l10n)
          : pages.error != null
          ? AppStatusView.error(
              title: l10n.journalMoreError,
              body: errorText(l10n, pages.error),
              onRetry: () => ref.read(provider.notifier).loadMore(),
            )
          : pages.loading
          ? const AppStatusView.loading()
          : null,
    );
    if (pages == null || (_bookmarksOnly && pages.entries.isEmpty)) return list;

    final now = DateTime.now();
    final milestones = ref.watch(milestonesProvider).value;
    return JourneyView(
      // Another list starts at its own first sign.
      key: ValueKey(_bookmarksOnly),
      stops: JourneyStop.from(
        pages.entries,
        today: _bookmarksOnly ? null : DateTime(now.year, now.month, now.day),
        end: pages.error != null
            ? JourneyEnd.error
            : pages.cursor != null
            ? JourneyEnd.loading
            : pages.entries.isEmpty
            ? JourneyEnd.none
            : JourneyEnd.start,
      ),
      stats: (
        memories: ref.watch(profileProvider).value?.entries,
        mood: ref.watch(overallMoodProvider).value,
        milestone: milestones?.firstOrNull?.title,
      ),
      actions: journeyActions(
        l10n,
        onSearch: () => context.push(AppRoutes.search),
        onCalendar: () => context.push(AppRoutes.calendar),
        bookmarksOnly: _bookmarksOnly,
        onBookmarksOnly: bookmarks,
      ),
      list: list,
      onEntry: (entry) => context.push(AppRoutes.entry(entry.id)),
      onWrite: () => context.push(AppRoutes.capture),
      onMood: () => context.push(AppRoutes.mood),
      onMilestones: () => context.push(AppRoutes.milestones),
      onRetry: loadMore,
      problem: pages.error == null ? null : errorText(l10n, pages.error),
      onNearEnd: () {
        if (pages.error == null) loadMore();
      },
      onRefresh: refresh,
    );
  }

  Widget _empty(AppLocalizations l10n) => _bookmarksOnly
      ? AppStatusView.empty(
          icon: AppIcons.star,
          title: l10n.journalNoSaved,
          body: l10n.journalNoSavedBody,
        )
      : AppStatusView.empty(
          art: AppArt.openBook,
          title: l10n.journalEmptyTitle,
          body: l10n.journalEmptyBody,
          actionLabel: l10n.journalWrite,
          onAction: () {
            context.push(AppRoutes.capture);
            return null;
          },
        );
}

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  late DateTime _month;
  int? _day;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _month = DateTime(today.year, today.month);
    _day = today.day;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = ref.watch(monthProvider(_month));
    final chosen = _day;
    Widget content = const SizedBox.shrink();
    if (days.hasError && !days.hasValue) {
      content = AsyncView(
        value: days,
        errorTitle: l10n.journalLoadError,
        onRetry: () => ref.refresh(monthProvider(_month).future),
        builder: (_, _) => const SizedBox.shrink(),
      );
    } else if (chosen != null) {
      final day = DateTime(_month.year, _month.month, chosen);
      content = AsyncView(
        value: ref.watch(dayProvider(day)),
        errorTitle: l10n.journalLoadError,
        onRetry: () => ref.refresh(dayProvider(day).future),
        builder: (_, entries) => DayEntries(
          entries: entries,
          onEntry: (entry) => context.push(AppRoutes.entry(entry.id)),
        ),
      );
    }
    return CalendarView(
      month: _month,
      moods: {
        for (final MapEntry(:key, :value) in (days.value ?? {}).entries)
          key: value?.mood,
      },
      selected: _day,
      dayContent: content,
      onDay: (day) => setState(() => _day = day),
      onMonth: (month) => setState(() {
        _month = month;
        final today = DateTime.now();
        _day = month.year == today.year && month.month == today.month
            ? today.day
            : null;
      }),
    );
  }
}

class MilestonesPage extends ConsumerWidget {
  const MilestonesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final milestones = ref.watch(milestonesProvider);
    if (milestones.value case final items? when items.isNotEmpty) {
      return MilestonesView(
        milestones: items,
        onOpen: (item) => context.push(AppRoutes.entry(item.entryId!)),
      );
    }
    return AppPage(
      title: l10n.milestonesTitle,
      children: [
        AsyncView(
          value: milestones,
          errorTitle: l10n.milestonesLoadError,
          onRetry: () => ref.refresh(milestonesProvider.future),
          builder: (_, _) => AppStatusView.empty(
            picture: const UserAvatar(action: AvatarAction.motivate),
            title: l10n.milestonesEmptyTitle,
            body: l10n.milestonesEmptyBody,
          ),
        ),
        AppButton(
          label: l10n.journalWrite,
          onPressed: () {
            context.push(AppRoutes.capture);
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
