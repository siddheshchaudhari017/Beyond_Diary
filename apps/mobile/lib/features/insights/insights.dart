import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum Period {
  thisWeek('this_week'),
  thisMonth('this_month'),
  lastMonth('last_month'),
  thisYear('this_year');

  const Period(this.code);

  final String code;

  String label(AppLocalizations l10n) => switch (this) {
    thisWeek => l10n.periodThisWeek,
    thisMonth => l10n.periodThisMonth,
    lastMonth => l10n.periodLastMonth,
    thisYear => l10n.periodThisYear,
  };
}

/// Every number was counted by the server.
class Insights {
  Insights.fromJson(Map<String, dynamic> json)
    : days = json['days'] as int,
      entries = json['entries'] as int,
      recordedDays = json['recordedDays'] as int,
      productiveDays = json['productiveDays'] as int,
      newLearnings = json['newLearnings'] as int,
      achievements = json['achievements'] as int,
      feeling = Feeling.from((json['mood'] as Map<String, dynamic>?)?['label']),
      moodScore = ((json['mood'] as Map<String, dynamic>?)?['score'] as num?)
          ?.toDouble(),
      summary = json['summary'] as String?;

  final int days;
  final int entries;
  final int recordedDays;
  final int productiveDays;
  final int newLearnings;
  final int achievements;

  /// How most days felt. Null when no mood is known.
  final Feeling? feeling;

  /// From 0, the hardest, to 1, the best.
  final double? moodScore;

  /// Written by the AI from the numbers. Null when it is not available.
  final String? summary;
}

final insightsProvider = FutureProvider.autoDispose.family<Insights, Period>((
  ref,
  period,
) async {
  ref.watch(diaryChangesProvider);
  return Insights.fromJson(
    await ref.watch(apiClientProvider).get('insights?period=${period.code}'),
  );
});

/// The mood of each day, by day of the month.
final moodProvider = FutureProvider.autoDispose.family<Map<int, Mood>, Period>((
  ref,
  period,
) async {
  ref.watch(diaryChangesProvider);
  final json = await ref
      .watch(apiClientProvider)
      .get('mood?period=${period.code}');
  return {
    for (final point
        in (json['points'] as List<dynamic>).cast<Map<String, dynamic>>())
      DateTime.parse(point['date'] as String).day: ?Feeling.from(point['mood'])
          ?.mood,
  };
});

/// The mood most recorded days ended with, over the whole diary.
final overallMoodProvider = FutureProvider.autoDispose<Feeling?>((ref) async {
  ref.watch(diaryChangesProvider);
  final json = await ref.watch(apiClientProvider).get('mood?period=all_time');
  final counts = json['summary'] as Map<String, dynamic>;
  Feeling? most;
  var highest = 0;
  for (final MapEntry(:key, :value) in counts.entries) {
    if (value case final int count when count > highest) {
      highest = count;
      most = Feeling.from(key);
    }
  }
  return most;
});

enum MentorReplyKind { answer, tooLittle, support }

typedef MentorReply = ({
  MentorReplyKind kind,
  String? text,
  List<String> entryIds,
});

/// Nothing said here is kept, on this device or on the server.
final mentorProvider = Provider<Future<MentorReply> Function(String)>(
  (ref) => (message) async {
    final json = await ref.read(apiClientProvider).postSlow('mentor/messages', {
      'message': message,
    });
    return (
      kind: switch (json['kind']) {
        'support' => MentorReplyKind.support,
        'not_enough_history' => MentorReplyKind.tooLittle,
        _ => MentorReplyKind.answer,
      },
      text: json['reply'] as String?,
      entryIds: (json['sourceEntryIds'] as List<dynamic>).cast<String>(),
    );
  },
);
