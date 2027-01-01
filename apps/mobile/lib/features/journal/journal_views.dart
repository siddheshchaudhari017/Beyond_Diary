import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/entry_card.dart';
import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/core/design/components/motion.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Search, bookmarks and calendar, at the top of the Journey tab.
List<Widget> journeyActions(
  AppLocalizations l10n, {
  required VoidCallback? onSearch,
  required VoidCallback onCalendar,
  required bool bookmarksOnly,
  required ValueChanged<bool> onBookmarksOnly,
}) => [
  if (onSearch != null)
    AppIconButton(
      icon: AppIcons.search,
      label: l10n.actionSearch,
      onPressed: onSearch,
    ),
  AppIconButton(
    icon: bookmarksOnly ? AppIcons.starSelected : AppIcons.star,
    label: l10n.journalSavedOnly,
    selected: bookmarksOnly,
    onPressed: () => onBookmarksOnly(!bookmarksOnly),
  ),
  AppIconButton(
    icon: AppIcons.calendar,
    label: l10n.calendarTitle,
    onPressed: onCalendar,
  ),
];

/// Board screen 7: the days one below the other. The Journey tab shows them
/// this way when the road does not fit (see `JourneyView`).
class TimelineView extends StatelessWidget {
  const TimelineView({
    required this.entries,
    required this.onEntry,
    required this.onCalendar,
    required this.bookmarksOnly,
    required this.onBookmarksOnly,
    this.onSearch,
    this.onNearEnd,
    this.onRefresh,
    this.status,
    super.key,
  });

  final List<EntrySummary> entries;
  final ValueChanged<EntrySummary> onEntry;
  final VoidCallback? onSearch;
  final VoidCallback onCalendar;
  final bool bookmarksOnly;
  final ValueChanged<bool> onBookmarksOnly;
  final VoidCallback? onNearEnd;
  final Future<void> Function()? onRefresh;

  /// Shown after the entries: loading, an error, or that there are none.
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.timelineTitle,
      onNearEnd: onNearEnd,
      onRefresh: onRefresh,
      actions: journeyActions(
        l10n,
        onSearch: onSearch,
        onCalendar: onCalendar,
        bookmarksOnly: bookmarksOnly,
        onBookmarksOnly: onBookmarksOnly,
      ),
      itemCount: entries.length + (status == null ? 0 : 1),
      itemBuilder: (context, index) {
        if (index == entries.length) return status!;
        final entry = entries[index];
        return Stack(
          children: [
            // The rail behind the date markers.
            PositionedDirectional(
              start: 23,
              top: 0,
              bottom: 0,
              width: 2,
              child: ColoredBox(color: context.colors.border),
            ),
            AppEntrance(
              key: ValueKey(entry.id),
              order: index < 6 ? index : 0,
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: _card(context, entry, onEntry),
              ),
            ),
          ],
        );
      },
      children: const [],
    );
  }
}

Widget _card(
  BuildContext context,
  EntrySummary entry,
  ValueChanged<EntrySummary> onEntry,
) => EntryCard(
  date: entry.date,
  title: entry.title,
  category: entry.category?.label(AppLocalizations.of(context)),
  mood: entry.feeling?.mood,
  bookmarked: entry.bookmarked,
  onTap: () => onEntry(entry),
);

/// Board screen 8.
class CalendarView extends StatelessWidget {
  const CalendarView({
    required this.month,
    required this.moods,
    required this.selected,
    required this.dayContent,
    required this.onDay,
    required this.onMonth,
    super.key,
  });

  final DateTime month;

  /// The days with an entry. A day without a mood has a plain dot.
  final Map<int, Mood?> moods;
  final int? selected;

  /// What was written on the selected day.
  final Widget dayContent;
  final ValueChanged<int> onDay;
  final ValueChanged<DateTime> onMonth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final days = DateTime(month.year, month.month + 1, 0).day;
    // Weeks start on Monday, as on the board.
    final lead = DateTime(month.year, month.month).weekday - 1;

    Widget cell(int day) {
      if (day < 1 || day > days) return const SizedBox(height: 52);
      final mood = moods[day];
      final chosen = day == selected;
      final date = DateFormat.yMMMMd(locale)
          .format(DateTime(month.year, month.month, day));
      return Semantics(
        button: true,
        selected: chosen,
        label: [
          date,
          if (mood != null)
            mood.label(l10n)
          else if (moods.containsKey(day))
            l10n.calendarHasEntry,
        ].join(', '),
        excludeSemantics: true,
        onTap: () => onDay(day),
        child: InkWell(
          onTap: () => onDay(day),
          borderRadius: AppRadii.medium,
          child: SizedBox(
            height: 52,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: chosen
                        ? BoxDecoration(shape: BoxShape.circle, color: c.brand)
                        : null,
                    child: Text(
                      '$day',
                      textScaler: TextScaler.noScaling,
                      style: context.text.titleSmall?.copyWith(
                        color: chosen ? c.onBrand : null,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 24,
                    child: mood != null
                        ? MoodFace(mood, size: 24)
                        : moods.containsKey(day)
                        ? Icon(AppIcons.dot, size: 8, color: c.textSecondary)
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget turn(IconData icon, String label, int by) => AppIconButton(
      icon: icon,
      label: label,
      onPressed: () => onMonth(DateTime(month.year, month.month + by)),
    );

    return AppPage(
      title: l10n.calendarTitle,
      children: [
        Row(
          children: [
            turn(AppIcons.back, l10n.calendarPrevious, -1),
            Expanded(
              child: Text(
                DateFormat.yMMMM(locale).format(month),
                style: context.text.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            turn(AppIcons.forward, l10n.calendarNext, 1),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    // 1 January 2024 was a Monday.
                    DateFormat.E(locale).format(DateTime(2024, 1, 1 + i)),
                    textScaler: TextScaler.noScaling,
                    style: context.text.labelMedium?.copyWith(
                      color: c.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
        for (var week = 0; week * 7 < lead + days; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(child: cell(week * 7 + i - lead + 1)),
            ],
          ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.spaceEvenly,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            for (final mood in Mood.values)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(child: MoodFace(mood, size: 30)),
                  const SizedBox(width: AppSpacing.xs),
                  Text(mood.label(l10n), style: context.text.titleSmall),
                ],
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        dayContent,
      ],
    );
  }
}

/// The entries of one day, below the calendar.
class DayEntries extends StatelessWidget {
  const DayEntries({required this.entries, required this.onEntry, super.key});

  final List<EntrySummary> entries;
  final ValueChanged<EntrySummary> onEntry;

  @override
  Widget build(BuildContext context) => entries.isEmpty
      ? Text(
          AppLocalizations.of(context).calendarNoEntry,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.textSecondary,
          ),
          textAlign: TextAlign.center,
        )
      : Column(
          children: [
            for (final entry in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _card(context, entry, onEntry),
              ),
          ],
        );
}

/// Board screen 9. Only moments that really happened are listed (OD-16).
class MilestonesView extends StatelessWidget {
  const MilestonesView({
    required this.milestones,
    required this.onOpen,
    super.key,
  });

  final List<Milestone> milestones;
  final ValueChanged<Milestone> onOpen;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppPage(
      title: AppLocalizations.of(context).milestonesTitle,
      itemCount: milestones.length,
      itemBuilder: (_, index) {
        final item = milestones[index];
        return AppEntrance(
          order: index < 6 ? index : 0,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: IconCard(
              icon: AppIcons.achievement,
              color: context.colors.warningSurface,
              title: item.title,
              body: DateFormat.yMMMd(locale).format(item.date),
              onTap: item.entryId == null ? null : () => onOpen(item),
            ),
          ),
        );
      },
      children: const [
        UserAvatar(
          action: AvatarAction.cheer,
          feeling: Feeling.happy,
          height: 190,
        ),
        SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
