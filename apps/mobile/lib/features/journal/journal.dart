import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Counts saved, edited and deleted entries. Everything calculated from them
/// watches this and loads again.
final diaryChangesProvider = NotifierProvider<DiaryChanges, int>(
  DiaryChanges.new,
);

class DiaryChanges extends Notifier<int> {
  @override
  int build() {
    // A new sign-in must never show the previous person's diary.
    ref.watch(authControllerProvider);
    return 0;
  }

  void changed() => state++;
}

class EntrySummary {
  EntrySummary.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      date = DateTime.parse(json['entryDate'] as String),
      title = json['title'] as String,
      feeling = Feeling.from(json['mood']),
      category = Category.from(json['category']),
      bookmarked = json['isBookmarked'] as bool;

  final String id;
  final DateTime date;
  final String title;
  final Feeling? feeling;
  final Category? category;
  final bool bookmarked;

  static List<EntrySummary> list(Map<String, dynamic> json) => [
    for (final item in json['items'] as List<dynamic>)
      EntrySummary.fromJson(item as Map<String, dynamic>),
  ];
}

class Entry extends EntrySummary {
  Entry.fromJson(super.json)
    : text = json['refinedText'] as String,
      original = json['rawText'] as String,
      audioUrl = json['audioUrl'] as String?,
      photos = [
        for (final photo in json['photos'] as List<dynamic>)
          (photo as Map<String, dynamic>)['url'] as String,
      ],
      super.fromJson();

  final String text;

  /// Exactly what the user said or typed. It never changes.
  final String original;
  final String? audioUrl;
  final List<String> photos;
}

class JournalPages {
  const JournalPages(
    this.entries,
    this.cursor, {
    this.loading = false,
    this.error,
  });

  final List<EntrySummary> entries;
  final String? cursor;

  /// Whether older entries are on their way.
  final bool loading;
  final Object? error;
}

/// Newest first, page by page. The argument shows bookmarks only.
final journalProvider = AsyncNotifierProvider.autoDispose
    .family<JournalController, JournalPages, bool>(JournalController.new);

class JournalController extends AsyncNotifier<JournalPages> {
  JournalController(this.bookmarksOnly);

  final bool bookmarksOnly;

  @override
  Future<JournalPages> build() async {
    ref.watch(diaryChangesProvider);
    final json = await ref.watch(apiClientProvider).get(_path());
    return JournalPages(EntrySummary.list(json), json['nextCursor'] as String?);
  }

  String _path([String? cursor]) => [
    'entries?limit=20',
    if (bookmarksOnly) 'bookmarked=true',
    if (cursor != null) 'cursor=$cursor',
  ].join('&');

  Future<void> loadMore() async {
    final now = state.value;
    if (now == null || now.cursor == null || now.loading) return;
    final waiting = JournalPages(now.entries, now.cursor, loading: true);
    state = AsyncData(waiting);
    try {
      final json = await ref.read(apiClientProvider).get(_path(now.cursor));
      // An entry saved meanwhile has already started the list again.
      if (!ref.mounted || state.value != waiting) return;
      state = AsyncData(
        JournalPages([
          ...now.entries,
          ...EntrySummary.list(json),
        ], json['nextCursor'] as String?),
      );
    } on ApiException catch (error) {
      if (!ref.mounted || state.value != waiting) return;
      state = AsyncData(JournalPages(now.entries, now.cursor, error: error));
    }
  }
}

final entryProvider = FutureProvider.autoDispose.family<Entry, String>((
  ref,
  id,
) async {
  ref.watch(diaryChangesProvider);
  return Entry.fromJson(await ref.watch(apiClientProvider).get('entries/$id'));
});

/// `YYYY-MM-DD`, as the server writes dates.
String dateCode(DateTime date) => date.toIso8601String().substring(0, 10);

/// The days of a month that have an entry, with their last known mood.
final monthProvider = FutureProvider.autoDispose
    .family<Map<int, Feeling?>, DateTime>((ref, month) async {
      ref.watch(diaryChangesProvider);
      final json = await ref
          .watch(apiClientProvider)
          .get('entries/calendar?month=${dateCode(month).substring(0, 7)}');
      return {
        for (final day in json['days'] as List<dynamic>)
          DateTime.parse((day as Map<String, dynamic>)['date'] as String)
              .day: Feeling.from(
            day['mood'],
          ),
      };
    });

final dayProvider = FutureProvider.autoDispose
    .family<List<EntrySummary>, DateTime>((ref, day) async {
      ref.watch(diaryChangesProvider);
      return EntrySummary.list(
        await ref
            .watch(apiClientProvider)
            .get('entries?limit=50&date=${dateCode(day)}'),
      );
    });

typedef Milestone = ({String id, String title, DateTime date, String? entryId});

final milestonesProvider = FutureProvider.autoDispose<List<Milestone>>((
  ref,
) async {
  ref.watch(diaryChangesProvider);
  final json = await ref.watch(apiClientProvider).get('milestones');
  return [
    for (final item in json['items'] as List<dynamic>)
      if (item case {
        'id': final String id,
        'title': final String title,
        'occurredOn': final String date,
      })
        (
          id: id,
          title: title,
          date: DateTime.parse(date),
          entryId: item['entryId'] as String?,
        ),
  ];
});

/// Changing and deleting entries. Both throw `ApiException` on failure.
final diaryEditorProvider = Provider<DiaryEditor>(DiaryEditor.new);

class DiaryEditor {
  DiaryEditor(this._ref);

  final Ref _ref;

  Future<void> change(String id, Map<String, Object?> changes) async {
    await _ref.read(apiClientProvider).patch('entries/$id', changes);
    _ref.read(diaryChangesProvider.notifier).changed();
  }

  Future<void> delete(String id) async {
    try {
      await _ref.read(apiClientProvider).delete('entries/$id');
    } on ApiException catch (error) {
      // Already gone, for example deleted on another phone.
      if (error.code != ApiException.notFound) rethrow;
    }
    _ref.read(diaryChangesProvider.notifier).changed();
  }
}
