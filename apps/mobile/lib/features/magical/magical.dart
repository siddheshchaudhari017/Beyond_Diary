import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

List<Map<String, dynamic>> _items(Map<String, dynamic> json, String key) =>
    (json[key] as List<dynamic>).cast<Map<String, dynamic>>();

typedef PastDay = ({
  int year,
  String entryId,
  DateTime date,
  Feeling? feeling,
  String snippet,
});

/// What was written on this day of the year, in every year.
final timeMachineProvider = FutureProvider.autoDispose
    .family<List<PastDay>, ({int month, int day})>((ref, on) async {
      ref.watch(diaryChangesProvider);
      final code = [
        on.month,
        on.day,
      ].map((n) => '$n'.padLeft(2, '0')).join('-');
      final json = await ref
          .watch(apiClientProvider)
          .get('magical/time-machine?monthDay=$code');
      return [
        for (final item in _items(json, 'items'))
          (
            year: item['year'] as int,
            entryId: item['entryId'] as String,
            date: DateTime.parse(item['entryDate'] as String),
            feeling: Feeling.from(item['mood']),
            snippet: item['snippet'] as String,
          ),
      ];
    });

typedef Scene = ({
  String entryId,
  DateTime date,

  /// The milestone's name, when the moment is one.
  String? title,
  String text,
  Feeling? feeling,
  String? photoUrl,
});

/// The moments that make the life movie and the podcast.
final recapProvider = FutureProvider.autoDispose<List<Scene>>((ref) async {
  ref.watch(diaryChangesProvider);
  final json = await ref.watch(apiClientProvider).get('magical/recap');
  return [
    for (final item in _items(json, 'scenes'))
      (
        entryId: item['entryId'] as String,
        date: DateTime.parse(item['entryDate'] as String),
        title: item['title'] as String?,
        text: item['text'] as String,
        feeling: Feeling.from(item['mood']),
        photoUrl: item['photoUrl'] as String?,
      ),
  ];
});

class Letter {
  Letter.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      opensOn = DateTime.tryParse('${json['deliverOn']}'),
      written = DateTime.parse(json['createdAt'] as String).toLocal(),
      ready = json['ready'] as bool,
      body = json['body'] as String?;

  final String id;

  /// Null when it can be opened at any time.
  final DateTime? opensOn;
  final DateTime written;

  /// The day has come.
  final bool ready;

  /// Missing in the list, so that a letter is not read by accident.
  final String? body;
}

final lettersProvider = FutureProvider.autoDispose<List<Letter>>((ref) async {
  ref.watch(diaryChangesProvider);
  return [
    for (final item in _items(
      await ref.watch(apiClientProvider).get('future-letters'),
      'items',
    ))
      Letter.fromJson(item),
  ];
});

final letterProvider = FutureProvider.autoDispose.family<Letter, String>((
  ref,
  id,
) async {
  ref.watch(diaryChangesProvider);
  return Letter.fromJson(
    await ref.watch(apiClientProvider).get('future-letters/$id'),
  );
});

/// All throw `ApiException` on failure.
final magicalProvider = Provider<MagicalActions>(MagicalActions.new);

class MagicalActions {
  MagicalActions(this._ref);

  final Ref _ref;

  ApiClient get _api => _ref.read(apiClientProvider);

  Future<void> writeLetter(String body, DateTime opensOn) async {
    await _api.post('future-letters', {
      'body': body,
      'deliverOn': dateCode(opensOn),
    });
    _ref.invalidate(lettersProvider);
  }

  Future<void> deleteLetter(String id) async {
    try {
      await _api.delete('future-letters/$id');
    } on ApiException catch (error) {
      if (error.code != ApiException.notFound) rethrow;
    }
    _ref.invalidate(lettersProvider);
  }

  /// One short line for each chosen entry, oldest first.
  Future<List<({DateTime date, String text})>> highlights(
    Iterable<String> entryIds,
  ) async => [
    for (final item in _items(
      await _api.post('share/highlights', {'entryIds': entryIds.toList()}),
      'items',
    ))
      (
        date: DateTime.parse(item['entryDate'] as String),
        text: item['text'] as String,
      ),
  ];
}
