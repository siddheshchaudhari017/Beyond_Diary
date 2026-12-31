// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Beyond Diary';

  @override
  String get navHome => 'Home';

  @override
  String get navJournal => 'Journal';

  @override
  String get navAdd => 'Add entry';

  @override
  String get navBook => 'Book';

  @override
  String get navProfile => 'Profile';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionShowPassword => 'Show password';

  @override
  String get actionHidePassword => 'Hide password';

  @override
  String get stateLoading => 'Loading';

  @override
  String get stateDone => 'Done';

  @override
  String get stateLocked => 'Locked';

  @override
  String get stateUnlocked => 'Unlocked';

  @override
  String get stateBookmarked => 'Bookmarked';

  @override
  String get sectionPendingTitle => 'Not built yet';

  @override
  String get sectionPendingBody => 'This section arrives in a later sprint.';

  @override
  String get openGallery => 'Design gallery';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeCartoon => 'Cartoon';

  @override
  String get themeDark => 'Dark';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count day streak',
      one: '1 day streak',
    );
    return '$_temp0';
  }

  @override
  String levelNumber(int level) {
    return 'Level $level';
  }

  @override
  String xpProgress(int current, int goal) {
    return '$current / $goal XP';
  }

  @override
  String progressCount(int current, int goal) {
    return '$current / $goal';
  }
}
