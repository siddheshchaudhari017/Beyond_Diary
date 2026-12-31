import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// How a day felt. The names are the server's codes; each belongs to one of
/// the board's four calendar moods.
enum Feeling {
  happy(Mood.great),
  excited(Mood.great),
  grateful(Mood.good),
  calm(Mood.good),
  reflective(Mood.okay),
  tired(Mood.okay),
  sad(Mood.notGood),
  stressed(Mood.notGood),
  angry(Mood.notGood);

  const Feeling(this.mood);

  final Mood mood;

  static Feeling? from(Object? code) => values.asNameMap()[code];

  String label(AppLocalizations l10n) => switch (this) {
    happy => l10n.feelingHappy,
    excited => l10n.feelingExcited,
    grateful => l10n.feelingGrateful,
    calm => l10n.feelingCalm,
    reflective => l10n.feelingReflective,
    tired => l10n.feelingTired,
    sad => l10n.feelingSad,
    stressed => l10n.feelingStressed,
    angry => l10n.feelingAngry,
  };
}

/// What an entry is about. The names are the server's codes.
enum Category {
  achievement(AppIcons.achievement),
  personal(AppIcons.person),
  learning(AppIcons.learning),
  family(AppIcons.family),
  work(AppIcons.work),
  health(AppIcons.health),
  friends(AppIcons.friends),
  travel(AppIcons.travel),
  hobbies(AppIcons.hobby),
  money(AppIcons.money);

  const Category(this.icon);

  final IconData icon;

  static Category? from(Object? code) => values.asNameMap()[code];

  String label(AppLocalizations l10n) => switch (this) {
    achievement => l10n.categoryAchievement,
    personal => l10n.categoryPersonal,
    learning => l10n.categoryLearning,
    family => l10n.categoryFamily,
    work => l10n.categoryWork,
    health => l10n.categoryHealth,
    friends => l10n.categoryFriends,
    travel => l10n.categoryTravel,
    hobbies => l10n.categoryHobbies,
    money => l10n.categoryMoney,
  };
}
