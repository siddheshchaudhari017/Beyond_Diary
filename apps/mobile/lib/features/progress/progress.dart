import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef Streak = ({int days, int best, List<bool> week});

final streakProvider = FutureProvider.autoDispose<Streak>((ref) async {
  ref.watch(diaryChangesProvider);
  final json = await ref.watch(apiClientProvider).get('gamification');
  return (
    days: json['streak'] as int,
    best: json['bestStreak'] as int,
    week: (json['week'] as List<dynamic>).cast<bool>(),
  );
});

typedef Achievement = ({
  String name,
  String description,
  int current,
  int goal,
  bool unlocked,
});

final achievementsProvider = FutureProvider.autoDispose<List<Achievement>>((
  ref,
) async {
  ref.watch(diaryChangesProvider);
  final json = await ref.watch(apiClientProvider).get('achievements');
  return [
    for (final item in json['items'] as List<dynamic>)
      if (item case {
        'name': final String name,
        'description': final String description,
        'progress': final int current,
        'goal': final int goal,
        'unlocked': final bool unlocked,
      })
        (
          name: name,
          description: description,
          current: current,
          goal: goal,
          unlocked: unlocked,
        ),
  ];
});
