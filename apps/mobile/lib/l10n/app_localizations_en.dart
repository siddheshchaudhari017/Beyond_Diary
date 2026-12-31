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
      zero: 'No streak yet',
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

  @override
  String get signUpTitle => 'Welcome!';

  @override
  String get signUpSubtitle => 'Create your account';

  @override
  String get fieldName => 'Your name';

  @override
  String get fieldEmail => 'Email address';

  @override
  String get fieldNewPassword => 'Create password';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldCode => '6-digit code';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get signUpAction => 'Sign up';

  @override
  String get logInAction => 'Log in';

  @override
  String get logOutAction => 'Log out';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get noAccount => 'New here?';

  @override
  String get continueWith => 'or continue with';

  @override
  String get socialGoogle => 'Google';

  @override
  String get socialApple => 'Apple';

  @override
  String get socialTestNote =>
      'Opens a test account in this development version.';

  @override
  String get logInTitle => 'Welcome back';

  @override
  String get logInSubtitle => 'Log in to open your diary';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get verifyTitle => 'Confirm your email';

  @override
  String verifyBody(String email) {
    return 'Enter the code we sent to $email. You can also do this later.';
  }

  @override
  String get verifyBodyNoEmail =>
      'Enter the code we sent to your email. You can also do this later.';

  @override
  String get verifyAction => 'Confirm';

  @override
  String get verifyLater => 'Later';

  @override
  String get verifyDone => 'Email confirmed';

  @override
  String get sendAgain => 'Send a new code';

  @override
  String get codeSent => 'A new code is on its way';

  @override
  String get resetTitle => 'Reset password';

  @override
  String get resetBody =>
      'Enter your email. If it has a password account, we will send a code.';

  @override
  String get resetSendCode => 'Send code';

  @override
  String resetCodeBody(String email) {
    return 'If $email has a password account, a code is on its way.';
  }

  @override
  String get resetNewPassword => 'New password';

  @override
  String get resetAction => 'Save new password';

  @override
  String get resetDone => 'Password changed. Log in with the new one';

  @override
  String get resetOtherEmail => 'Use another email';

  @override
  String get profileEmailPending => 'Email not confirmed yet';

  @override
  String get profileConfirmEmail => 'Confirm email';

  @override
  String get profileLoadError => 'Could not load your profile';

  @override
  String get errorName => 'Enter your name';

  @override
  String get errorEmail => 'Enter an address like name@example.com';

  @override
  String get errorPasswordShort => 'Use at least 8 characters';

  @override
  String get errorPasswordLong => 'Use at most 128 characters';

  @override
  String get errorPasswordEmpty => 'Enter your password';

  @override
  String get errorCode => 'Enter the 6 digits from the email';

  @override
  String get errorWrongLogin => 'Email or password is incorrect';

  @override
  String get errorEmailTaken =>
      'An account with this email already exists. Log in instead';

  @override
  String get errorEmailOtherMethod =>
      'This email already has an account. Sign in the way you did before';

  @override
  String get errorWrongCode => 'The code is wrong or has expired';

  @override
  String get errorCodeTooSoon => 'Wait a little before asking for another code';

  @override
  String get errorOffline =>
      'Could not connect. Check your internet and try again';

  @override
  String get errorTooMany => 'Too many tries. Wait a minute and try again';

  @override
  String get errorUnknown => 'Something went wrong. Try again';

  @override
  String homeGreeting(String name) {
    return 'Hey, $name!';
  }

  @override
  String get homeInvitation => 'Ready to write today\'s chapter?';

  @override
  String get homeStreakStart => 'Start one today';

  @override
  String get homeStreakContinue => 'Keep it up!';

  @override
  String get homeWrite => 'Write today\'s entry';

  @override
  String get homeJourney => 'View journey';

  @override
  String xpTotal(int xp) {
    return '$xp XP';
  }

  @override
  String get statEntries => 'Entries';

  @override
  String get statStreak => 'Streak';

  @override
  String get statMilestones => 'Milestones';

  @override
  String get accountType => 'Account type';

  @override
  String get accountFree => 'Free';

  @override
  String get accountPremium => 'Premium';

  @override
  String get journalEmptyTitle => 'Your journey starts here';

  @override
  String get journalEmptyBody =>
      'Your entries will appear here, day by day. Writing is not built yet.';

  @override
  String get bookEmptyTitle => 'Your life story';

  @override
  String get bookEmptyBody =>
      'Your entries will grow into chapters here. The book is not built yet.';

  @override
  String get captureEmptyTitle => 'How was your day?';

  @override
  String get captureEmptyBody =>
      'Soon you can speak or type your day here. This is not built yet.';
}
