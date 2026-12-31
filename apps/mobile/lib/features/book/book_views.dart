import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/night_scope.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Board screen 11. Drawn only; connected in Sprint 10.
class BookView extends StatelessWidget {
  const BookView({
    required this.chapters,
    required this.pages,
    required this.onRead,
    this.completion,
    super.key,
  });

  final int chapters;
  final int pages;

  /// Percent. Null until its formula is decided.
  final int? completion;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) =>
      NightScope(child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.navBook,
      children: [
        AppArtwork(
          context.colors.nightAccents ? AppArt.bookCoverDark : AppArt.bookCover,
          height: 340,
        ),
        const SizedBox(height: AppSpacing.xl),
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: StatTile(value: '$chapters', label: l10n.bookChapters),
              ),
              Expanded(
                child: StatTile(value: '$pages', label: l10n.bookPages),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (completion case final percent?) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.bookCompletion(percent),
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppProgressBar(current: percent, goal: 100),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        AppButton(
          label: l10n.bookRead,
          style: AppButtonStyle.gold,
          onPressed: () {
            onRead();
            return null;
          },
        ),
      ],
    );
  }
}

/// Board screen 12. Drawn only; connected in Sprint 10.
class ChapterView extends StatelessWidget {
  const ChapterView({
    required this.number,
    required this.title,
    required this.date,
    required this.text,
    required this.bookmarked,
    required this.onShare,
    required this.onBookmark,
    this.art,
    super.key,
  });

  final int number;
  final String title;
  final DateTime date;
  final String text;
  final AppArt? art;
  final bool bookmarked;
  final VoidCallback onShare;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppPage(
      title: l10n.chapterNumber(number),
      actions: [
        AppIconButton(
          icon: AppIcons.share,
          label: l10n.actionShare,
          onPressed: onShare,
        ),
        AppIconButton(
          icon: bookmarked ? AppIcons.starSelected : AppIcons.star,
          label: l10n.actionBookmark,
          selected: bookmarked,
          onPressed: onBookmark,
        ),
      ],
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.text.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          DateFormat.yMMMMd(locale).format(date),
          style: context.text.titleSmall?.copyWith(
            color: context.colors.brandText,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        if (art case final picture?) ...[
          AppArtwork(picture, height: 220),
          const SizedBox(height: AppSpacing.lg),
        ],
        Text(text, style: context.text.bodyLarge?.copyWith(height: 1.7)),
      ],
    );
  }
}
