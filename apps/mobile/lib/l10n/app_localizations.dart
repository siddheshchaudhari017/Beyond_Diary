import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Beyond Diary'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get navJournal;

  /// No description provided for @navAdd.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get navAdd;

  /// No description provided for @navBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get navBook;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get actionShowPassword;

  /// No description provided for @actionHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get actionHidePassword;

  /// No description provided for @stateLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get stateLoading;

  /// No description provided for @stateDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stateDone;

  /// No description provided for @stateLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get stateLocked;

  /// No description provided for @stateUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get stateUnlocked;

  /// No description provided for @stateBookmarked.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked'**
  String get stateBookmarked;

  /// No description provided for @openGallery.
  ///
  /// In en, this message translates to:
  /// **'Design gallery'**
  String get openGallery;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeCartoon.
  ///
  /// In en, this message translates to:
  /// **'Cartoon'**
  String get themeCartoon;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak yet} =1{1 day streak} other{{count} day streak}}'**
  String streakDays(int count);

  /// No description provided for @levelNumber.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelNumber(int level);

  /// No description provided for @xpProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {goal} XP'**
  String xpProgress(int current, int goal);

  /// No description provided for @progressCount.
  ///
  /// In en, this message translates to:
  /// **'{current} / {goal}'**
  String progressCount(int current, int goal);

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get signUpTitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get signUpSubtitle;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get fieldName;

  /// No description provided for @fieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get fieldEmail;

  /// No description provided for @fieldNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Create password'**
  String get fieldNewPassword;

  /// No description provided for @fieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// No description provided for @fieldCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get fieldCode;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHint;

  /// No description provided for @signUpAction.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUpAction;

  /// No description provided for @logInAction.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logInAction;

  /// No description provided for @logOutAction.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOutAction;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get noAccount;

  /// No description provided for @continueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get continueWith;

  /// No description provided for @socialGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get socialGoogle;

  /// No description provided for @socialApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get socialApple;

  /// No description provided for @socialTestNote.
  ///
  /// In en, this message translates to:
  /// **'Opens a test account in this development version.'**
  String get socialTestNote;

  /// No description provided for @logInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get logInTitle;

  /// No description provided for @logInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to open your diary'**
  String get logInSubtitle;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent to {email}. You can also do this later.'**
  String verifyBody(String email);

  /// No description provided for @verifyBodyNoEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent to your email. You can also do this later.'**
  String get verifyBodyNoEmail;

  /// No description provided for @verifyAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get verifyAction;

  /// No description provided for @verifyLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get verifyLater;

  /// No description provided for @verifyDone.
  ///
  /// In en, this message translates to:
  /// **'Email confirmed'**
  String get verifyDone;

  /// No description provided for @sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get sendAgain;

  /// No description provided for @codeSent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way'**
  String get codeSent;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetTitle;

  /// No description provided for @resetBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your email. If it has a password account, we will send a code.'**
  String get resetBody;

  /// No description provided for @resetSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get resetSendCode;

  /// No description provided for @resetCodeBody.
  ///
  /// In en, this message translates to:
  /// **'If {email} has a password account, a code is on its way.'**
  String resetCodeBody(String email);

  /// No description provided for @resetNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get resetNewPassword;

  /// No description provided for @resetAction.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get resetAction;

  /// No description provided for @resetDone.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Log in with the new one'**
  String get resetDone;

  /// No description provided for @resetOtherEmail.
  ///
  /// In en, this message translates to:
  /// **'Use another email'**
  String get resetOtherEmail;

  /// No description provided for @profileEmailPending.
  ///
  /// In en, this message translates to:
  /// **'Email not confirmed yet'**
  String get profileEmailPending;

  /// No description provided for @profileConfirmEmail.
  ///
  /// In en, this message translates to:
  /// **'Confirm email'**
  String get profileConfirmEmail;

  /// No description provided for @profileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile'**
  String get profileLoadError;

  /// No description provided for @errorName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get errorName;

  /// No description provided for @errorEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter an address like name@example.com'**
  String get errorEmail;

  /// No description provided for @errorPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get errorPasswordShort;

  /// No description provided for @errorPasswordLong.
  ///
  /// In en, this message translates to:
  /// **'Use at most 128 characters'**
  String get errorPasswordLong;

  /// No description provided for @errorPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get errorPasswordEmpty;

  /// No description provided for @errorCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits from the email'**
  String get errorCode;

  /// No description provided for @errorWrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect'**
  String get errorWrongLogin;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Log in instead'**
  String get errorEmailTaken;

  /// No description provided for @errorEmailOtherMethod.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Sign in the way you did before'**
  String get errorEmailOtherMethod;

  /// No description provided for @errorWrongCode.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired'**
  String get errorWrongCode;

  /// No description provided for @errorCodeTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Wait a little before asking for another code'**
  String get errorCodeTooSoon;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not connect. Check your internet and try again'**
  String get errorOffline;

  /// No description provided for @errorTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a minute and try again'**
  String get errorTooMany;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again'**
  String get errorUnknown;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hey, {name}!'**
  String homeGreeting(String name);

  /// No description provided for @homeInvitation.
  ///
  /// In en, this message translates to:
  /// **'Ready to write today\'s chapter?'**
  String get homeInvitation;

  /// No description provided for @homeStreakStart.
  ///
  /// In en, this message translates to:
  /// **'Start one today'**
  String get homeStreakStart;

  /// No description provided for @homeStreakContinue.
  ///
  /// In en, this message translates to:
  /// **'Keep it up!'**
  String get homeStreakContinue;

  /// No description provided for @homeWrite.
  ///
  /// In en, this message translates to:
  /// **'Write today\'s entry'**
  String get homeWrite;

  /// No description provided for @homeJourney.
  ///
  /// In en, this message translates to:
  /// **'View journey'**
  String get homeJourney;

  /// No description provided for @xpTotal.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String xpTotal(int xp);

  /// No description provided for @statEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get statEntries;

  /// No description provided for @statStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get statStreak;

  /// No description provided for @statMilestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get statMilestones;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountType;

  /// No description provided for @accountFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get accountFree;

  /// No description provided for @accountPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get accountPremium;

  /// No description provided for @journalEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your journey starts here'**
  String get journalEmptyTitle;

  /// No description provided for @journalEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your entries will appear here, day by day. Writing is not built yet.'**
  String get journalEmptyBody;

  /// No description provided for @bookEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your life story'**
  String get bookEmptyTitle;

  /// No description provided for @bookEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your entries will grow into chapters here. The book is not built yet.'**
  String get bookEmptyBody;

  /// No description provided for @captureEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your day?'**
  String get captureEmptyTitle;

  /// No description provided for @captureEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Soon you can speak or type your day here. This is not built yet.'**
  String get captureEmptyBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
