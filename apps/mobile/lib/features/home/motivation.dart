import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Why the character behaves as it does. The names are the server's codes.
enum MotivationReason {
  firstEntry('first_entry'),
  hardDays('hard_days'),
  hardToday('hard_today'),
  achievement('achievement'),
  streakGoal('streak_goal'),
  improving('improving'),
  doneToday('done_today'),
  keepStreak('keep_streak'),
  comeBack('come_back'),
  steady('steady');

  const MotivationReason(this.code);

  final String code;
}

typedef Motivation = ({
  MotivationReason reason,

  /// Belongs to the reason, such as the days of the streak.
  int count,
  Feeling? feeling,
  AvatarAction action,

  /// The AI's own words about this diary. Null while there are none.
  String? message,
});

/// Three looks are enough for an answer of the AI.
const _pause = Duration(seconds: 3);
const _looks = 3;

/// What the server read out of the whole diary: first what the numbers say,
/// then what the AI makes of it.
final motivationProvider = StreamProvider.autoDispose<Motivation>((ref) async* {
  ref.watch(diaryChangesProvider);
  final api = ref.watch(apiClientProvider);
  for (var look = 0; look <= _looks; look++) {
    final json = await api.get('insights/motivation');
    yield (
      reason: MotivationReason.values.firstWhere(
        (reason) => reason.code == json['reason'],
        orElse: () => MotivationReason.steady,
      ),
      count: json['count'] as int,
      feeling: Feeling.from(json['feeling']),
      action:
          AvatarAction.values.asNameMap()[json['gesture']] ?? AvatarAction.wave,
      message: json['message'] as String?,
    );
    if (json['updating'] != true) return;
    await Future<void>.delayed(_pause);
    if (!ref.mounted) return;
  }
});

/// Until the server has answered, the profile already says enough.
Motivation motivationFrom(Profile profile) => (
  reason: profile.entriesToday > 0
      ? MotivationReason.doneToday
      : profile.streak > 0
      ? MotivationReason.keepStreak
      : MotivationReason.firstEntry,
  count: profile.streak,
  feeling: Feeling.happy,
  action: AvatarAction.wave,
  message: null,
);

extension MotivationWords on Motivation {
  /// One sentence below the greeting.
  String sentence(AppLocalizations l10n) =>
      message ??
      switch (reason) {
        MotivationReason.firstEntry => l10n.motivateFirst,
        MotivationReason.hardDays => l10n.motivateHard,
        MotivationReason.hardToday => l10n.motivateHardToday,
        MotivationReason.achievement => l10n.motivateAchievement,
        MotivationReason.streakGoal => l10n.motivateStreakGoal(count),
        MotivationReason.improving => l10n.motivateImproving,
        MotivationReason.doneToday => l10n.motivateDone,
        MotivationReason.keepStreak => l10n.homeInvitation,
        MotivationReason.comeBack => l10n.motivateComeBack(count),
        MotivationReason.steady => l10n.motivateSteady(count),
      };

  /// Two or three words beside the streak.
  String cheer(AppLocalizations l10n) => switch (reason) {
    MotivationReason.firstEntry => l10n.homeStreakStart,
    MotivationReason.hardDays || MotivationReason.hardToday => l10n.cheerHard,
    MotivationReason.achievement => l10n.cheerAchievement,
    MotivationReason.streakGoal => l10n.cheerStreakGoal,
    MotivationReason.improving => l10n.cheerImproving,
    MotivationReason.doneToday => l10n.cheerDone,
    MotivationReason.comeBack => l10n.cheerComeBack,
    MotivationReason.keepStreak ||
    MotivationReason.steady => l10n.homeStreakContinue,
  };
}
