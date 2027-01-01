import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/book/book.dart';
import 'package:beyond_diary/features/premium/story_book.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// "May 2026 – January 2027", from the first chapter to the last.
String bookMonths(BuildContext context, List<ChapterInfo> chapters) {
  final format = DateFormat.yMMMM(
    Localizations.localeOf(context).toLanguageTag(),
  );
  return {
    for (final chapter in [
      ...chapters.take(1),
      if (chapters.isNotEmpty) chapters.last,
    ])
      format.format(chapter.month),
  }.join(' – ');
}

/// The cover of the user's own book, with their own character reading on it.
class UserBookCover extends ConsumerWidget {
  const UserBookCover({this.height = 340, super.key});

  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ExcludeSemantics(
    child: Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BookCover.edges,
          boxShadow: [
            BoxShadow(
              color: BookCover.shadow,
              blurRadius: height * 0.07,
              offset: Offset(height * 0.02, height * 0.035),
            ),
          ],
        ),
        child: SizedBox(
          height: height,
          width: height * BookCover.width / BookCover.height,
          // Words on a picture of a book keep their place.
          child: MediaQuery.withNoTextScaling(
            child: BookCover(
              title: AppLocalizations.of(context).bookCoverTitle,
              author: ref.watch(profileProvider).value?.name ?? '',
              months: bookMonths(
                context,
                ref.watch(chaptersProvider).value ?? const [],
              ),
              avatar: ref.watch(userAvatarProvider),
              alive: true,
            ),
          ),
        ),
      ),
    ),
  );
}
