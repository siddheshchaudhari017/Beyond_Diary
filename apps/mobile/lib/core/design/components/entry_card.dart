import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// One journal entry with its date marker.
class EntryCard extends StatelessWidget {
  const EntryCard({
    required this.date,
    required this.title,
    required this.onTap,
    this.category,
    this.mood,
    this.bookmarked = false,
    super.key,
  });

  final DateTime date;
  final String title;
  final String? category;
  final Mood? mood;
  final bool bookmarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final onRail = context.text.titleMedium?.copyWith(color: c.onRail);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: DateFormat.yMMMMd(locale).format(date),
          excludeSemantics: true,
          child: Container(
            constraints: const BoxConstraints(minWidth: 48),
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: c.rail,
              borderRadius: AppRadii.small,
            ),
            child: Column(
              children: [
                Text(DateFormat.d(locale).format(date), style: onRail),
                Text(
                  DateFormat.MMM(locale).format(date),
                  style: context.text.labelSmall?.copyWith(color: c.onRail),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppCard(
            onTap: onTap,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.text.bodyLarge,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (category != null || mood != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            if (mood != null) ...[
                              MoodIcon(mood!, size: AppSizes.iconSmall),
                              const SizedBox(width: AppSpacing.sm),
                            ],
                            if (category != null)
                              Flexible(child: AppTag(category!)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (bookmarked)
                  Icon(
                    AppIcons.starSelected,
                    color: c.highlight,
                    semanticLabel: AppLocalizations.of(context).stateBookmarked,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
