import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/entry_card.dart';
import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

typedef JournalItem = ({
  DateTime date,
  String title,
  String category,
  bool bookmarked,
});

/// Board screen 7. Drawn only; connected in Sprint 8.
class TimelineView extends StatelessWidget {
  const TimelineView({
    required this.entries,
    required this.onEntry,
    required this.onSearch,
    required this.onCalendar,
    super.key,
  });

  final List<JournalItem> entries;
  final ValueChanged<JournalItem> onEntry;
  final VoidCallback onSearch;
  final VoidCallback onCalendar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.timelineTitle,
      actions: [
        AppIconButton(
          icon: AppIcons.search,
          label: l10n.actionSearch,
          onPressed: onSearch,
        ),
        AppIconButton(
          icon: AppIcons.calendar,
          label: l10n.calendarTitle,
          onPressed: onCalendar,
        ),
      ],
      children: [
        Stack(
          children: [
            // The rail behind the date markers.
            PositionedDirectional(
              start: 23,
              top: 0,
              bottom: 0,
              width: 2,
              child: ColoredBox(color: context.colors.border),
            ),
            Column(
              children: [
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: EntryCard(
                      date: entry.date,
                      title: entry.title,
                      category: entry.category,
                      bookmarked: entry.bookmarked,
                      onTap: () => onEntry(entry),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// Board screen 8. Drawn only; connected in Sprint 8.
class CalendarView extends StatelessWidget {
  const CalendarView({
    required this.month,
    required this.moods,
    required this.selected,
    required this.entries,
    required this.onDay,
    required this.onMonth,
    required this.onEntry,
    super.key,
  });

  final DateTime month;

  /// By day of the month.
  final Map<int, Mood> moods;
  final int selected;

  /// Written on the selected day.
  final List<JournalItem> entries;
  final ValueChanged<int> onDay;
  final ValueChanged<DateTime> onMonth;
  final ValueChanged<JournalItem> onEntry;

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
        label: mood == null ? date : '$date, ${mood.label(l10n)}',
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
                  if (mood == null)
                    const SizedBox(height: 14)
                  else
                    Icon(mood.icon, size: 14, color: mood.color(c)),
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
                  Icon(mood.icon, size: 16, color: mood.color(c)),
                  const SizedBox(width: AppSpacing.xs),
                  Text(mood.label(l10n), style: context.text.titleSmall),
                ],
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: EntryCard(
              date: entry.date,
              title: entry.title,
              category: entry.category,
              bookmarked: entry.bookmarked,
              onTap: () => onEntry(entry),
            ),
          ),
      ],
    );
  }
}

/// Board screen 9. Drawn only; connected in Sprint 8.
class MilestonesView extends StatelessWidget {
  const MilestonesView({
    required this.milestones,
    required this.onOpen,
    super.key,
  });

  /// A milestone without a date has not happened yet.
  final List<({IconData icon, String name, DateTime? date})> milestones;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppPage(
      title: l10n.milestonesTitle,
      children: [
        for (final item in milestones)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: IconCard(
              icon: item.icon,
              title: item.name,
              body: item.date == null
                  ? l10n.milestoneUpcoming
                  : DateFormat.yMMMd(locale).format(item.date!),
              onTap: () => onOpen(item.name),
            ),
          ),
      ],
    );
  }
}
