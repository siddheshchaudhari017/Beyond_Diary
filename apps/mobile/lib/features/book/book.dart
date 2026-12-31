import 'dart:convert';

import 'package:beyond_diary/core/design/theme_controller.dart';
import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef BookFacts = ({int chapters, int pages, int completion, bool updating});

/// How long to wait before asking again whether new chapters are ready.
const _checkAgain = Duration(seconds: 4);

final bookProvider = FutureProvider.autoDispose<BookFacts>((ref) async {
  ref.watch(diaryChangesProvider);
  final json = await ref.watch(apiClientProvider).get('biography');
  final facts = (
    chapters: json['chapters'] as int,
    pages: json['pages'] as int,
    completion: json['completionPct'] as int,
    updating: json['updating'] as bool,
  );
  if (facts.updating) {
    var watched = true;
    ref.onDispose(() => watched = false);
    Future<void>.delayed(_checkAgain, () {
      if (!watched) return;
      ref
        ..invalidate(chaptersProvider)
        ..invalidateSelf();
    }).ignore();
  }
  return facts;
});

class ChapterInfo {
  ChapterInfo.fromJson(Map<String, dynamic> json, [int? number])
    : id = json['id'] as String,
      number = number ?? json['number'] as int,
      title = json['title'] as String,
      month = DateTime.parse('${json['period']}-01'),
      edited = json['userEdited'] as bool,
      version = json['updatedAt'] as String;

  final String id;
  final int number;
  final String title;
  final DateTime month;

  /// Written by the user. The app never changes it by itself.
  final bool edited;

  /// Changes whenever the text does.
  final String version;
}

final chaptersProvider = FutureProvider.autoDispose<List<ChapterInfo>>((
  ref,
) async {
  ref.watch(diaryChangesProvider);
  final json = await ref.watch(apiClientProvider).get('biography/chapters');
  return [
    for (final item in json['items'] as List<dynamic>)
      ChapterInfo.fromJson(item as Map<String, dynamic>),
  ];
});

typedef ChapterText = ({String content, List<String> photos});

/// One chapter's text. The version makes a changed chapter load again.
final chapterProvider = FutureProvider.autoDispose
    .family<ChapterText, ({String id, String version})>((ref, chapter) async {
      final json = await ref
          .watch(apiClientProvider)
          .get('biography/chapters/${chapter.id}');
      return (
        content: json['content'] as String,
        photos: [
          for (final photo in json['photos'] as List<dynamic>)
            (photo as Map<String, dynamic>)['url'] as String,
        ],
      );
    });

/// Changing the book. Both throw `ApiException` on failure.
final bookEditorProvider = Provider<BookEditor>(BookEditor.new);

class BookEditor {
  BookEditor(this._ref);

  final Ref _ref;

  Future<void> change(String id, Map<String, Object?> changes) async {
    await _ref.read(apiClientProvider).patch('biography/chapters/$id', changes);
    _reload();
  }

  /// Null writes the whole book again, except the chapters the user edited.
  Future<void> writeAgain(String? chapterId) async {
    await _ref.read(apiClientProvider).post('biography/regenerate', {
      'chapterId': chapterId,
    });
    _reload();
  }

  void _reload() => _ref
    ..invalidate(bookProvider)
    ..invalidate(chaptersProvider);
}

/// A place in the book. Letters, not pages, so it stays right when the text
/// size or the screen changes.
typedef BookPlace = ({String chapterId, int offset});

Map<String, Object> _toJson(BookPlace place) => {
  'chapter': place.chapterId,
  'offset': place.offset,
};

BookPlace? _fromJson(Object? json) => switch (json) {
  {'chapter': final String id, 'offset': final int offset} => (
    chapterId: id,
    offset: offset,
  ),
  _ => null,
};

Object? _decode(String? text) {
  try {
    return text == null ? null : jsonDecode(text);
  } on FormatException {
    return null;
  }
}

/// Where this person stopped reading and what they marked. Kept on this
/// device, and without any words from the diary.
final bookPlacesProvider = NotifierProvider<BookPlaces, List<BookPlace>>(
  BookPlaces.new,
);

class BookPlaces extends Notifier<List<BookPlace>> {
  String get _user => ref.read(apiClientProvider).userId;

  @override
  List<BookPlace> build() {
    ref.watch(authControllerProvider);
    final saved = _decode(
      ref.watch(sharedPreferencesProvider).getString('book-marks-$_user'),
    );
    return [
      if (saved is List)
        for (final item in saved) ?_fromJson(item),
    ];
  }

  void toggle(BookPlace place, {required bool Function(BookPlace) same}) {
    state = state.any(same)
        ? [
            for (final mark in state)
              if (!same(mark)) mark,
          ]
        : [...state, place];
    ref
        .read(sharedPreferencesProvider)
        .setString(
          'book-marks-$_user',
          jsonEncode([for (final mark in state) _toJson(mark)]),
        );
  }

  BookPlace? get last => _fromJson(
    _decode(ref.read(sharedPreferencesProvider).getString('book-place-$_user')),
  );

  /// The account is gone, so this device forgets it too.
  void forget() {
    ref.read(sharedPreferencesProvider)
      ..remove('book-marks-$_user')
      ..remove('book-place-$_user');
    state = const [];
  }

  set last(BookPlace? place) => ref
      .read(sharedPreferencesProvider)
      .setString(
        'book-place-$_user',
        jsonEncode(place == null ? null : _toJson(place)),
      );
}
