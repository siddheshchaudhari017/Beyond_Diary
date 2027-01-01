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
  /// **'Journey'**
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

  /// No description provided for @motivateFirst.
  ///
  /// In en, this message translates to:
  /// **'Ready to write your first chapter?'**
  String get motivateFirst;

  /// No description provided for @motivateHard.
  ///
  /// In en, this message translates to:
  /// **'The last days were heavy. One line is enough today.'**
  String get motivateHard;

  /// No description provided for @motivateHardToday.
  ///
  /// In en, this message translates to:
  /// **'That was a hard day. You wrote it down, and that is brave.'**
  String get motivateHardToday;

  /// No description provided for @motivateAchievement.
  ///
  /// In en, this message translates to:
  /// **'You did something great. Be proud of it!'**
  String get motivateAchievement;

  /// No description provided for @motivateStreakGoal.
  ///
  /// In en, this message translates to:
  /// **'{count} days in a row. That is wonderful!'**
  String motivateStreakGoal(int count);

  /// No description provided for @motivateImproving.
  ///
  /// In en, this message translates to:
  /// **'Your days are getting brighter. Keep going!'**
  String get motivateImproving;

  /// No description provided for @motivateDone.
  ///
  /// In en, this message translates to:
  /// **'Today is safe in your book. Want to add more?'**
  String get motivateDone;

  /// No description provided for @motivateComeBack.
  ///
  /// In en, this message translates to:
  /// **'{count} days without a word. Your story missed you!'**
  String motivateComeBack(int count);

  /// No description provided for @motivateSteady.
  ///
  /// In en, this message translates to:
  /// **'Today is written. {count} days in a row!'**
  String motivateSteady(int count);

  /// No description provided for @cheerHard.
  ///
  /// In en, this message translates to:
  /// **'Be kind to yourself'**
  String get cheerHard;

  /// No description provided for @cheerAchievement.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get cheerAchievement;

  /// No description provided for @cheerStreakGoal.
  ///
  /// In en, this message translates to:
  /// **'What a streak!'**
  String get cheerStreakGoal;

  /// No description provided for @cheerImproving.
  ///
  /// In en, this message translates to:
  /// **'It shows!'**
  String get cheerImproving;

  /// No description provided for @cheerDone.
  ///
  /// In en, this message translates to:
  /// **'Well done today!'**
  String get cheerDone;

  /// No description provided for @cheerComeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get cheerComeBack;

  /// No description provided for @homeProgress.
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get homeProgress;

  /// No description provided for @homeDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get homeDetails;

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
  /// **'View Journey'**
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

  /// No description provided for @bookEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your life story'**
  String get bookEmptyTitle;

  /// No description provided for @bookEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your entries grow into chapters here. Write the first one.'**
  String get bookEmptyBody;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @stateOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get stateOff;

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Goal'**
  String get homeToday;

  /// No description provided for @homeLogged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry logged} other{{count} entries logged}}'**
  String homeLogged(int count);

  /// No description provided for @homeNothingToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing written yet today'**
  String get homeNothingToday;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your settings'**
  String get settingsLoadError;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminderTitle;

  /// No description provided for @reminderDaily.
  ///
  /// In en, this message translates to:
  /// **'Remind me every day'**
  String get reminderDaily;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get reminderTime;

  /// No description provided for @reminderPush.
  ///
  /// In en, this message translates to:
  /// **'Phone notification'**
  String get reminderPush;

  /// No description provided for @reminderEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get reminderEmail;

  /// No description provided for @reminderNotSentYet.
  ///
  /// In en, this message translates to:
  /// **'Email reminders work now. Phone notifications are not connected yet.'**
  String get reminderNotSentYet;

  /// No description provided for @soundTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder sound'**
  String get soundTitle;

  /// No description provided for @soundChime.
  ///
  /// In en, this message translates to:
  /// **'Chime'**
  String get soundChime;

  /// No description provided for @soundDefault.
  ///
  /// In en, this message translates to:
  /// **'Phone default'**
  String get soundDefault;

  /// No description provided for @soundSilent.
  ///
  /// In en, this message translates to:
  /// **'Silent'**
  String get soundSilent;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & security'**
  String get privacyTitle;

  /// No description provided for @privacyAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI processing'**
  String get privacyAiTitle;

  /// No description provided for @privacyAiBody.
  ///
  /// In en, this message translates to:
  /// **'What you say or type may be sent to AI providers to turn it into text, find what matters and write your book.'**
  String get privacyAiBody;

  /// No description provided for @privacyStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Private storage'**
  String get privacyStorageTitle;

  /// No description provided for @privacyStorageBody.
  ///
  /// In en, this message translates to:
  /// **'Your entries, voice and photos are stored in the cloud. Only you can open them in the app.'**
  String get privacyStorageBody;

  /// No description provided for @privacyReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'You approve first'**
  String get privacyReviewTitle;

  /// No description provided for @privacyReviewBody.
  ///
  /// In en, this message translates to:
  /// **'You see every entry before it is saved. Your original words are kept beside the polished version.'**
  String get privacyReviewBody;

  /// No description provided for @privacyRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get privacyRemindersTitle;

  /// No description provided for @privacyRemindersBody.
  ///
  /// In en, this message translates to:
  /// **'If you turn them on, reminders can come as a notification or by email.'**
  String get privacyRemindersBody;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpTitle;

  /// No description provided for @helpCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'The email code does not arrive'**
  String get helpCodeTitle;

  /// No description provided for @helpCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Check the spam folder and the address on Profile. You can ask for a new code after one minute. A code works for 10 minutes.'**
  String get helpCodeBody;

  /// No description provided for @helpPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'I forgot my password'**
  String get helpPasswordTitle;

  /// No description provided for @helpPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Log out, open Log in and choose Forgot password. We send a code to your email. Saving a new password signs out all your phones.'**
  String get helpPasswordBody;

  /// No description provided for @helpThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Changing the colours'**
  String get helpThemeTitle;

  /// No description provided for @helpThemeBody.
  ///
  /// In en, this message translates to:
  /// **'Open Settings, then Theme. Your choice follows you to a new phone.'**
  String get helpThemeBody;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About us'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Speak or write about your day. Beyond Diary turns your days into the story of your life.'**
  String get aboutBody;

  /// No description provided for @aboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Open source licences'**
  String get aboutLicences;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @fieldTagline.
  ///
  /// In en, this message translates to:
  /// **'Tagline'**
  String get fieldTagline;

  /// No description provided for @taglineHint.
  ///
  /// In en, this message translates to:
  /// **'A few words about you'**
  String get taglineHint;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your life.\nYour story.\nYour legacy.'**
  String get onboardingTitle;

  /// No description provided for @onboardingBody.
  ///
  /// In en, this message translates to:
  /// **'Every day you live is a chapter worth remembering.'**
  String get onboardingBody;

  /// No description provided for @onboardingBegin.
  ///
  /// In en, this message translates to:
  /// **'Let\'s begin'**
  String get onboardingBegin;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Speak or type'**
  String get onboardingCaptureTitle;

  /// No description provided for @onboardingCaptureBody.
  ///
  /// In en, this message translates to:
  /// **'Tell the diary about your day in your own words. A minute is enough.'**
  String get onboardingCaptureBody;

  /// No description provided for @onboardingBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Watch your book grow'**
  String get onboardingBookTitle;

  /// No description provided for @onboardingBookBody.
  ///
  /// In en, this message translates to:
  /// **'Your days become chapters of your own biography.'**
  String get onboardingBookBody;

  /// No description provided for @onboardingPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Private by design'**
  String get onboardingPrivacyTitle;

  /// No description provided for @onboardingPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'AI providers process what you say and type.\nYour diary is stored privately in the cloud.\nReminders can come as notifications or email.\nSaving your book as a file needs Premium.'**
  String get onboardingPrivacyBody;

  /// No description provided for @onboardingCreate.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get onboardingCreate;

  /// No description provided for @onboardingHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get onboardingHaveAccount;

  /// No description provided for @onboardingProgress.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String onboardingProgress(int page, int total);

  /// No description provided for @privacyPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Your book as a file'**
  String get privacyPremiumTitle;

  /// No description provided for @privacyPremiumBody.
  ///
  /// In en, this message translates to:
  /// **'Reading your book in the app is free. Saving or printing it as a file needs Premium.'**
  String get privacyPremiumBody;

  /// No description provided for @moodGreat.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get moodGreat;

  /// No description provided for @moodGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get moodGood;

  /// No description provided for @moodOkay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get moodOkay;

  /// No description provided for @moodNotGood.
  ///
  /// In en, this message translates to:
  /// **'Not good'**
  String get moodNotGood;

  /// No description provided for @moodTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood tracker'**
  String get moodTitle;

  /// No description provided for @moodSummary.
  ///
  /// In en, this message translates to:
  /// **'Mood summary'**
  String get moodSummary;

  /// No description provided for @moodTouch.
  ///
  /// In en, this message translates to:
  /// **'Touch a day to see its mood'**
  String get moodTouch;

  /// No description provided for @moodChart.
  ///
  /// In en, this message translates to:
  /// **'Mood chart with {count} days recorded'**
  String moodChart(int count);

  /// No description provided for @promptTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your day?'**
  String get promptTitle;

  /// No description provided for @promptBody.
  ///
  /// In en, this message translates to:
  /// **'Share the highlights of your day.'**
  String get promptBody;

  /// No description provided for @recordingTitle.
  ///
  /// In en, this message translates to:
  /// **'I\'m listening...'**
  String get recordingTitle;

  /// No description provided for @recordingBody.
  ///
  /// In en, this message translates to:
  /// **'Speak about your day'**
  String get recordingBody;

  /// No description provided for @recordingStopHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the button to stop'**
  String get recordingStopHint;

  /// No description provided for @recordingStop.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get recordingStop;

  /// No description provided for @previewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview your entry'**
  String get previewTitle;

  /// No description provided for @previewBody.
  ///
  /// In en, this message translates to:
  /// **'Here\'s what we captured'**
  String get previewBody;

  /// No description provided for @previewMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get previewMood;

  /// No description provided for @previewCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get previewCategory;

  /// No description provided for @previewBookmark.
  ///
  /// In en, this message translates to:
  /// **'Add a bookmark?'**
  String get previewBookmark;

  /// No description provided for @previewSave.
  ///
  /// In en, this message translates to:
  /// **'Save entry'**
  String get previewSave;

  /// No description provided for @timelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Your journey'**
  String get timelineTitle;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPrevious;

  /// No description provided for @calendarNext.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNext;

  /// No description provided for @milestonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your milestones'**
  String get milestonesTitle;

  /// No description provided for @milestoneUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get milestoneUpcoming;

  /// No description provided for @actionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actionSearch;

  /// No description provided for @actionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// No description provided for @actionBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get actionBookmark;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @periodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periodLabel;

  /// No description provided for @bookChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get bookChapters;

  /// No description provided for @bookPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get bookPages;

  /// No description provided for @bookCompletion.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String bookCompletion(int percent);

  /// No description provided for @bookRead.
  ///
  /// In en, this message translates to:
  /// **'Read my book'**
  String get bookRead;

  /// No description provided for @chapterNumber.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String chapterNumber(int number);

  /// No description provided for @streakTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the streak!'**
  String get streakTitle;

  /// No description provided for @streakPraise.
  ///
  /// In en, this message translates to:
  /// **'You are amazing!'**
  String get streakPraise;

  /// No description provided for @streakRewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get streakRewards;

  /// No description provided for @stateNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get stateNotDone;

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// No description provided for @insightsAi.
  ///
  /// In en, this message translates to:
  /// **'AI insight'**
  String get insightsAi;

  /// No description provided for @mentorTitle.
  ///
  /// In en, this message translates to:
  /// **'AI mentor'**
  String get mentorTitle;

  /// No description provided for @mentorImprove.
  ///
  /// In en, this message translates to:
  /// **'Let\'s improve together'**
  String get mentorImprove;

  /// No description provided for @journalEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your entries will appear here, day by day.'**
  String get journalEmptyBody;

  /// No description provided for @promptStart.
  ///
  /// In en, this message translates to:
  /// **'Speak or type'**
  String get promptStart;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get actionKeep;

  /// No description provided for @promptSmile.
  ///
  /// In en, this message translates to:
  /// **'What made you smile today?'**
  String get promptSmile;

  /// No description provided for @promptToughest.
  ///
  /// In en, this message translates to:
  /// **'What was the toughest part?'**
  String get promptToughest;

  /// No description provided for @promptLearned.
  ///
  /// In en, this message translates to:
  /// **'Did you learn something new?'**
  String get promptLearned;

  /// No description provided for @promptChoose.
  ///
  /// In en, this message translates to:
  /// **'How do you want to tell it?'**
  String get promptChoose;

  /// No description provided for @promptSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get promptSpeak;

  /// No description provided for @promptType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get promptType;

  /// No description provided for @draftTitle.
  ///
  /// In en, this message translates to:
  /// **'You have an unsaved entry'**
  String get draftTitle;

  /// No description provided for @draftVoice.
  ///
  /// In en, this message translates to:
  /// **'Recording, {length}'**
  String draftVoice(String length);

  /// No description provided for @draftContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get draftContinue;

  /// No description provided for @writeTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell me about your day'**
  String get writeTitle;

  /// No description provided for @writeField.
  ///
  /// In en, this message translates to:
  /// **'Your day in your own words'**
  String get writeField;

  /// No description provided for @writePreview.
  ///
  /// In en, this message translates to:
  /// **'See preview'**
  String get writePreview;

  /// No description provided for @writeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write a few words first'**
  String get writeEmpty;

  /// No description provided for @writeSaved.
  ///
  /// In en, this message translates to:
  /// **'Kept on this device until you save it'**
  String get writeSaved;

  /// No description provided for @recordingStopMic.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic to stop'**
  String get recordingStopMic;

  /// No description provided for @recordingPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get recordingPaused;

  /// No description provided for @recordingPausedBody.
  ///
  /// In en, this message translates to:
  /// **'Your words are kept. Go on when you are ready.'**
  String get recordingPausedBody;

  /// No description provided for @recordingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue recording'**
  String get recordingContinue;

  /// No description provided for @recordingFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get recordingFinish;

  /// No description provided for @recordingLimit.
  ///
  /// In en, this message translates to:
  /// **'That is the longest recording. Here is what we captured'**
  String get recordingLimit;

  /// No description provided for @micDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'The microphone is off'**
  String get micDeniedTitle;

  /// No description provided for @micDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone for Beyond Diary in your phone or browser settings, or type instead.'**
  String get micDeniedBody;

  /// No description provided for @micFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The recording did not start'**
  String get micFailedTitle;

  /// No description provided for @micFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Another app may be using the microphone. Try again, or type instead.'**
  String get micFailedBody;

  /// No description provided for @typeInstead.
  ///
  /// In en, this message translates to:
  /// **'Type instead'**
  String get typeInstead;

  /// No description provided for @thinkingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading your day...'**
  String get thinkingTitle;

  /// No description provided for @thinkingVoice.
  ///
  /// In en, this message translates to:
  /// **'Turning your voice into words'**
  String get thinkingVoice;

  /// No description provided for @thinkingText.
  ///
  /// In en, this message translates to:
  /// **'Finding what matters'**
  String get thinkingText;

  /// No description provided for @thinkingAlmost.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get thinkingAlmost;

  /// No description provided for @previewFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The preview is not ready'**
  String get previewFailedTitle;

  /// No description provided for @previewSilentTitle.
  ///
  /// In en, this message translates to:
  /// **'No words were heard'**
  String get previewSilentTitle;

  /// No description provided for @previewSilentBody.
  ///
  /// In en, this message translates to:
  /// **'Move closer to the microphone and speak again. Nothing was saved.'**
  String get previewSilentBody;

  /// No description provided for @previewVoiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Your voice could not be turned into words right now. The recording is kept, so you can try again later or type instead.'**
  String get previewVoiceFailed;

  /// No description provided for @previewText.
  ///
  /// In en, this message translates to:
  /// **'Your entry'**
  String get previewText;

  /// No description provided for @previewFallback.
  ///
  /// In en, this message translates to:
  /// **'AI help is not available right now, so these are your own words. You can save them as they are.'**
  String get previewFallback;

  /// No description provided for @previewOriginal.
  ///
  /// In en, this message translates to:
  /// **'Your original words'**
  String get previewOriginal;

  /// No description provided for @previewMilestone.
  ///
  /// In en, this message translates to:
  /// **'Mark as a milestone?'**
  String get previewMilestone;

  /// No description provided for @previewPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get previewPhotos;

  /// No description provided for @previewDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard entry'**
  String get previewDiscard;

  /// No description provided for @previewDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this entry?'**
  String get previewDiscardTitle;

  /// No description provided for @previewDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'What you said or wrote will be deleted from this device.'**
  String get previewDiscardBody;

  /// No description provided for @previewExpired.
  ///
  /// In en, this message translates to:
  /// **'This preview is too old. Go back and open it again. Your words are kept.'**
  String get previewExpired;

  /// No description provided for @choose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get choose;

  /// No description provided for @photoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get photoAdd;

  /// No description provided for @photoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photoRemove;

  /// No description provided for @photoCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoCamera;

  /// No description provided for @photoLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get photoLibrary;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'This photo could not be added'**
  String get photoFailed;

  /// No description provided for @photoLimit.
  ///
  /// In en, this message translates to:
  /// **'You can add {count} photos'**
  String photoLimit(int count);

  /// No description provided for @photoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo {number}'**
  String photoLabel(int number);

  /// No description provided for @profilePhotoChange.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profilePhotoChange;

  /// No description provided for @profilePhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get profilePhotoRemove;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved!'**
  String get savedTitle;

  /// No description provided for @savedBody.
  ///
  /// In en, this message translates to:
  /// **'Another page of your story.'**
  String get savedBody;

  /// No description provided for @savedXp.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String savedXp(int xp);

  /// No description provided for @savedLevel.
  ///
  /// In en, this message translates to:
  /// **'You reached level {level}!'**
  String savedLevel(int level);

  /// No description provided for @savedBadge.
  ///
  /// In en, this message translates to:
  /// **'New badge: {name}'**
  String savedBadge(String name);

  /// No description provided for @savedView.
  ///
  /// In en, this message translates to:
  /// **'View entry'**
  String get savedView;

  /// No description provided for @feelingHappy.
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get feelingHappy;

  /// No description provided for @feelingExcited.
  ///
  /// In en, this message translates to:
  /// **'Excited'**
  String get feelingExcited;

  /// No description provided for @feelingGrateful.
  ///
  /// In en, this message translates to:
  /// **'Grateful'**
  String get feelingGrateful;

  /// No description provided for @feelingCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get feelingCalm;

  /// No description provided for @feelingReflective.
  ///
  /// In en, this message translates to:
  /// **'Reflective'**
  String get feelingReflective;

  /// No description provided for @feelingTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get feelingTired;

  /// No description provided for @feelingSad.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get feelingSad;

  /// No description provided for @feelingStressed.
  ///
  /// In en, this message translates to:
  /// **'Stressed'**
  String get feelingStressed;

  /// No description provided for @feelingAngry.
  ///
  /// In en, this message translates to:
  /// **'Angry'**
  String get feelingAngry;

  /// No description provided for @categoryAchievement.
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get categoryAchievement;

  /// No description provided for @categoryPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get categoryPersonal;

  /// No description provided for @categoryLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get categoryLearning;

  /// No description provided for @categoryFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get categoryFamily;

  /// No description provided for @categoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get categoryWork;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// No description provided for @categoryFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get categoryFriends;

  /// No description provided for @categoryTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get categoryTravel;

  /// No description provided for @categoryHobbies.
  ///
  /// In en, this message translates to:
  /// **'Hobbies'**
  String get categoryHobbies;

  /// No description provided for @categoryMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get categoryMoney;

  /// No description provided for @journalLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your entries'**
  String get journalLoadError;

  /// No description provided for @journalMoreError.
  ///
  /// In en, this message translates to:
  /// **'Could not load older entries'**
  String get journalMoreError;

  /// No description provided for @journalSavedOnly.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks only'**
  String get journalSavedOnly;

  /// No description provided for @journalNoSaved.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet'**
  String get journalNoSaved;

  /// No description provided for @journalNoSavedBody.
  ///
  /// In en, this message translates to:
  /// **'Bookmark an entry to find it here.'**
  String get journalNoSavedBody;

  /// No description provided for @journalWrite.
  ///
  /// In en, this message translates to:
  /// **'Write an entry'**
  String get journalWrite;

  /// No description provided for @journeyTagline.
  ///
  /// In en, this message translates to:
  /// **'A visual journey of your life, one memory at a time'**
  String get journeyTagline;

  /// No description provided for @journeyReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get journeyReadMore;

  /// No description provided for @journeyToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get journeyToday;

  /// No description provided for @journeyTodayBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing written yet today. What will you remember about it?'**
  String get journeyTodayBody;

  /// No description provided for @journeyFirstBody.
  ///
  /// In en, this message translates to:
  /// **'Your road starts here. Every day you write puts up a new sign.'**
  String get journeyFirstBody;

  /// No description provided for @journeySoon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get journeySoon;

  /// No description provided for @journeyStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get journeyStart;

  /// No description provided for @journeyStartTitle.
  ///
  /// In en, this message translates to:
  /// **'This is where it all began'**
  String get journeyStartTitle;

  /// No description provided for @journeyStartBody.
  ///
  /// In en, this message translates to:
  /// **'You have reached the first day of your diary.'**
  String get journeyStartBody;

  /// No description provided for @journeyBackToNow.
  ///
  /// In en, this message translates to:
  /// **'Back to the newest day'**
  String get journeyBackToNow;

  /// No description provided for @journeyLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading earlier days'**
  String get journeyLoading;

  /// No description provided for @journeySwipe.
  ///
  /// In en, this message translates to:
  /// **'Swipe up for earlier days'**
  String get journeySwipe;

  /// No description provided for @journeyNextEntry.
  ///
  /// In en, this message translates to:
  /// **'Next entry of this day'**
  String get journeyNextEntry;

  /// No description provided for @journeyCount.
  ///
  /// In en, this message translates to:
  /// **'{number} of {total}'**
  String journeyCount(int number, int total);

  /// No description provided for @journeyMemories.
  ///
  /// In en, this message translates to:
  /// **'Total memories'**
  String get journeyMemories;

  /// No description provided for @journeyMood.
  ///
  /// In en, this message translates to:
  /// **'Overall mood'**
  String get journeyMood;

  /// No description provided for @journeyMostly.
  ///
  /// In en, this message translates to:
  /// **'Mostly {mood}'**
  String journeyMostly(String mood);

  /// No description provided for @journeyMilestone.
  ///
  /// In en, this message translates to:
  /// **'Latest milestone'**
  String get journeyMilestone;

  /// No description provided for @journeyNone.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get journeyNone;

  /// No description provided for @flameTouch.
  ///
  /// In en, this message translates to:
  /// **'Touch the fire'**
  String get flameTouch;

  /// No description provided for @calendarNoEntry.
  ///
  /// In en, this message translates to:
  /// **'No entry on this day'**
  String get calendarNoEntry;

  /// No description provided for @calendarHasEntry.
  ///
  /// In en, this message translates to:
  /// **'has an entry'**
  String get calendarHasEntry;

  /// No description provided for @entryTitle.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get entryTitle;

  /// No description provided for @entryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get entryEdit;

  /// No description provided for @entryVoice.
  ///
  /// In en, this message translates to:
  /// **'Your recording'**
  String get entryVoice;

  /// No description provided for @entryPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get entryPlay;

  /// No description provided for @entryPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get entryPause;

  /// No description provided for @entryVoiceError.
  ///
  /// In en, this message translates to:
  /// **'The recording could not be played'**
  String get entryVoiceError;

  /// No description provided for @entryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get entryDeleteTitle;

  /// No description provided for @entryDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its text, recording, photos and milestone are deleted for good.'**
  String get entryDeleteBody;

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get entryDeleted;

  /// No description provided for @entryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Entry saved'**
  String get entryUpdated;

  /// No description provided for @entryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not open this entry'**
  String get entryLoadError;

  /// No description provided for @milestonesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No milestones yet'**
  String get milestonesEmptyTitle;

  /// No description provided for @milestonesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When you save a big moment, it appears here.'**
  String get milestonesEmptyBody;

  /// No description provided for @milestonesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your milestones'**
  String get milestonesLoadError;

  /// No description provided for @progressLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your progress'**
  String get progressLoadError;

  /// No description provided for @streakStart.
  ///
  /// In en, this message translates to:
  /// **'Write today to start a streak'**
  String get streakStart;

  /// No description provided for @streakBest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Best: 1 day} other{Best: {count} days}}'**
  String streakBest(int count);

  /// No description provided for @achievementsOpen.
  ///
  /// In en, this message translates to:
  /// **'All achievements'**
  String get achievementsOpen;

  /// No description provided for @actionUnbookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get actionUnbookmark;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionHome.
  ///
  /// In en, this message translates to:
  /// **'Go to the start'**
  String get actionHome;

  /// No description provided for @pageCream.
  ///
  /// In en, this message translates to:
  /// **'Cream'**
  String get pageCream;

  /// No description provided for @pageWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get pageWhite;

  /// No description provided for @pageSepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get pageSepia;

  /// No description provided for @pageNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get pageNight;

  /// No description provided for @readerPage.
  ///
  /// In en, this message translates to:
  /// **'{page} of {total}'**
  String readerPage(int page, int total);

  /// No description provided for @readerContents.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get readerContents;

  /// No description provided for @readerText.
  ///
  /// In en, this message translates to:
  /// **'Text and page colour'**
  String get readerText;

  /// No description provided for @readerMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get readerMore;

  /// No description provided for @readerPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get readerPrevious;

  /// No description provided for @readerNext.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get readerNext;

  /// No description provided for @readerMarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get readerMarks;

  /// No description provided for @readerNoMarks.
  ///
  /// In en, this message translates to:
  /// **'Open a page and tap the bookmark to find it here.'**
  String get readerNoMarks;

  /// No description provided for @readerSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get readerSize;

  /// No description provided for @readerSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get readerSmaller;

  /// No description provided for @readerLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get readerLarger;

  /// No description provided for @readerColor.
  ///
  /// In en, this message translates to:
  /// **'Page colour'**
  String get readerColor;

  /// No description provided for @bookLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not open your book'**
  String get bookLoadError;

  /// No description provided for @bookSave.
  ///
  /// In en, this message translates to:
  /// **'Save as PDF'**
  String get bookSave;

  /// No description provided for @bookUpdating.
  ///
  /// In en, this message translates to:
  /// **'New pages are being written'**
  String get bookUpdating;

  /// No description provided for @bookCompletionHint.
  ///
  /// In en, this message translates to:
  /// **'How much of the last year your diary covers.'**
  String get bookCompletionHint;

  /// No description provided for @chapterLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not open this chapter'**
  String get chapterLoadError;

  /// No description provided for @chapterEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit chapter'**
  String get chapterEdit;

  /// No description provided for @chapterEditHint.
  ///
  /// In en, this message translates to:
  /// **'Your version is never changed by itself. New days get a chapter of their own.'**
  String get chapterEditHint;

  /// No description provided for @chapterTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get chapterTitle;

  /// No description provided for @chapterText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get chapterText;

  /// No description provided for @chapterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write a title and some text first'**
  String get chapterEmpty;

  /// No description provided for @chapterSaved.
  ///
  /// In en, this message translates to:
  /// **'Chapter saved'**
  String get chapterSaved;

  /// No description provided for @chapterAgain.
  ///
  /// In en, this message translates to:
  /// **'Write again'**
  String get chapterAgain;

  /// No description provided for @chapterAgainTitle.
  ///
  /// In en, this message translates to:
  /// **'Write this chapter again?'**
  String get chapterAgainTitle;

  /// No description provided for @chapterAgainBody.
  ///
  /// In en, this message translates to:
  /// **'The chapter is written again from your entries. The present text is replaced.'**
  String get chapterAgainBody;

  /// No description provided for @chapterAgainEdited.
  ///
  /// In en, this message translates to:
  /// **'You changed this chapter yourself. Your version is replaced by a new one from your entries.'**
  String get chapterAgainEdited;

  /// No description provided for @chapterAgainStarted.
  ///
  /// In en, this message translates to:
  /// **'The chapter is being written again'**
  String get chapterAgainStarted;

  /// No description provided for @chapterShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share this chapter?'**
  String get chapterShareTitle;

  /// No description provided for @chapterShareBody.
  ///
  /// In en, this message translates to:
  /// **'Its full text goes to the app or person you choose next.'**
  String get chapterShareBody;

  /// No description provided for @searchField.
  ///
  /// In en, this message translates to:
  /// **'What are you looking for?'**
  String get searchField;

  /// No description provided for @searchGo.
  ///
  /// In en, this message translates to:
  /// **'Start search'**
  String get searchGo;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Ask in your own words, for example:'**
  String get searchHint;

  /// No description provided for @searchExampleProud.
  ///
  /// In en, this message translates to:
  /// **'When did I feel proud?'**
  String get searchExampleProud;

  /// No description provided for @searchExampleFamily.
  ///
  /// In en, this message translates to:
  /// **'Time with my family'**
  String get searchExampleFamily;

  /// No description provided for @searchExampleLearned.
  ///
  /// In en, this message translates to:
  /// **'Something new I learned'**
  String get searchExampleLearned;

  /// No description provided for @searchError.
  ///
  /// In en, this message translates to:
  /// **'The search did not work'**
  String get searchError;

  /// No description provided for @searchNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get searchNothing;

  /// No description provided for @searchNothingBody.
  ///
  /// In en, this message translates to:
  /// **'Try other words, or fewer of them.'**
  String get searchNothingBody;

  /// No description provided for @searchFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry found} other{{count} entries found}}'**
  String searchFound(int count);

  /// No description provided for @searchWordsOnly.
  ///
  /// In en, this message translates to:
  /// **'Only exact words were compared, because search by meaning is not available right now.'**
  String get searchWordsOnly;

  /// No description provided for @periodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get periodThisWeek;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get periodLastMonth;

  /// No description provided for @periodThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get periodThisYear;

  /// No description provided for @insightsGlance.
  ///
  /// In en, this message translates to:
  /// **'At a glance'**
  String get insightsGlance;

  /// No description provided for @insightsRecorded.
  ///
  /// In en, this message translates to:
  /// **'Days recorded'**
  String get insightsRecorded;

  /// No description provided for @insightsMostly.
  ///
  /// In en, this message translates to:
  /// **'Mostly {feeling}'**
  String insightsMostly(String feeling);

  /// No description provided for @insightsProductive.
  ///
  /// In en, this message translates to:
  /// **'Productive days'**
  String get insightsProductive;

  /// No description provided for @insightsLearnings.
  ///
  /// In en, this message translates to:
  /// **'New learnings'**
  String get insightsLearnings;

  /// No description provided for @insightsSummary.
  ///
  /// In en, this message translates to:
  /// **'{entries, plural, =1{You wrote 1 entry} other{You wrote {entries} entries}} on {days, plural, =1{1 day} other{{days} days}}.'**
  String insightsSummary(int entries, int days);

  /// No description provided for @insightsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your insights'**
  String get insightsLoadError;

  /// No description provided for @insightsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet'**
  String get insightsEmpty;

  /// No description provided for @insightsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Write an entry in this period and its numbers appear here.'**
  String get insightsEmptyBody;

  /// No description provided for @dayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String dayCount(int count);

  /// No description provided for @thingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing} other{{count} things}}'**
  String thingCount(int count);

  /// No description provided for @moodLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your moods'**
  String get moodLoadError;

  /// No description provided for @moodEmpty.
  ///
  /// In en, this message translates to:
  /// **'No moods in this month'**
  String get moodEmpty;

  /// No description provided for @moodEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'The mood of every entry you save appears here.'**
  String get moodEmptyBody;

  /// No description provided for @moodBetter.
  ///
  /// In en, this message translates to:
  /// **'Your mood is better than last month.'**
  String get moodBetter;

  /// No description provided for @moodHarder.
  ///
  /// In en, this message translates to:
  /// **'This month feels harder than the last one. Be kind to yourself.'**
  String get moodHarder;

  /// No description provided for @moodSame.
  ///
  /// In en, this message translates to:
  /// **'Your mood is about the same as last month.'**
  String get moodSame;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @setupStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {count}'**
  String setupStep(int step, int count);

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get setupTitle;

  /// No description provided for @setupBody.
  ///
  /// In en, this message translates to:
  /// **'You can change all of this later in Settings.'**
  String get setupBody;

  /// No description provided for @setupReminderEmail.
  ///
  /// In en, this message translates to:
  /// **'Send it to my email'**
  String get setupReminderEmail;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी (Hindi)'**
  String get languageHindi;

  /// No description provided for @languageMarathi.
  ///
  /// In en, this message translates to:
  /// **'मराठी (Marathi)'**
  String get languageMarathi;

  /// No description provided for @languageNote.
  ///
  /// In en, this message translates to:
  /// **'The language of your book. The menus are in English for now.'**
  String get languageNote;

  /// No description provided for @readyTitle.
  ///
  /// In en, this message translates to:
  /// **'You are all set, {name}!'**
  String readyTitle(String name);

  /// No description provided for @readyBody.
  ///
  /// In en, this message translates to:
  /// **'Your diary is ready. How was your day? Tell it your first memory.'**
  String get readyBody;

  /// No description provided for @readyWrite.
  ///
  /// In en, this message translates to:
  /// **'Add my first entry'**
  String get readyWrite;

  /// No description provided for @readyLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get readyLater;

  /// No description provided for @avatarTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is the hero of your story?'**
  String get avatarTitle;

  /// No description provided for @avatarBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a character. Next you pick the hair, the face and the clothes.'**
  String get avatarBody;

  /// No description provided for @avatarMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get avatarMale;

  /// No description provided for @avatarFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get avatarFemale;

  /// No description provided for @avatarEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit avatar'**
  String get avatarEdit;

  /// No description provided for @avatarCreate.
  ///
  /// In en, this message translates to:
  /// **'Create avatar'**
  String get avatarCreate;

  /// No description provided for @avatarClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get avatarClose;

  /// No description provided for @avatarUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get avatarUndo;

  /// No description provided for @avatarRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get avatarRedo;

  /// No description provided for @avatarSurprise.
  ///
  /// In en, this message translates to:
  /// **'Surprise me'**
  String get avatarSurprise;

  /// No description provided for @avatarSaved.
  ///
  /// In en, this message translates to:
  /// **'Your avatar is saved'**
  String get avatarSaved;

  /// No description provided for @avatarLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the wardrobe'**
  String get avatarLoadError;

  /// No description provided for @avatarTrying.
  ///
  /// In en, this message translates to:
  /// **'Trying on'**
  String get avatarTrying;

  /// No description provided for @avatarLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get avatarLeaveTitle;

  /// No description provided for @avatarLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes to the avatar will be lost.'**
  String get avatarLeaveBody;

  /// No description provided for @avatarLeaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get avatarLeaveAction;

  /// No description provided for @avatarTabLooks.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get avatarTabLooks;

  /// No description provided for @avatarTabFashion.
  ///
  /// In en, this message translates to:
  /// **'Fashion'**
  String get avatarTabFashion;

  /// No description provided for @avatarPartBody.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get avatarPartBody;

  /// No description provided for @avatarPartSkin.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get avatarPartSkin;

  /// No description provided for @avatarPartHair.
  ///
  /// In en, this message translates to:
  /// **'Hair style'**
  String get avatarPartHair;

  /// No description provided for @avatarPartEyes.
  ///
  /// In en, this message translates to:
  /// **'Eyes'**
  String get avatarPartEyes;

  /// No description provided for @avatarPartBrows.
  ///
  /// In en, this message translates to:
  /// **'Eyebrows'**
  String get avatarPartBrows;

  /// No description provided for @avatarPartMouth.
  ///
  /// In en, this message translates to:
  /// **'Mouth'**
  String get avatarPartMouth;

  /// No description provided for @avatarPartBeard.
  ///
  /// In en, this message translates to:
  /// **'Beard'**
  String get avatarPartBeard;

  /// No description provided for @avatarPartTop.
  ///
  /// In en, this message translates to:
  /// **'Tops'**
  String get avatarPartTop;

  /// No description provided for @avatarPartBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottoms'**
  String get avatarPartBottom;

  /// No description provided for @avatarPartShoes.
  ///
  /// In en, this message translates to:
  /// **'Shoes'**
  String get avatarPartShoes;

  /// No description provided for @avatarPartGlasses.
  ///
  /// In en, this message translates to:
  /// **'Glasses'**
  String get avatarPartGlasses;

  /// No description provided for @avatarPartHat.
  ///
  /// In en, this message translates to:
  /// **'Hats'**
  String get avatarPartHat;

  /// No description provided for @avatarPartColour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get avatarPartColour;

  /// No description provided for @avatarItem.
  ///
  /// In en, this message translates to:
  /// **'{part}: {name}'**
  String avatarItem(String part, String name);

  /// No description provided for @avatarPremiumItem.
  ///
  /// In en, this message translates to:
  /// **'{item}, Premium'**
  String avatarPremiumItem(String item);

  /// No description provided for @avatarPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Looking great!'**
  String get avatarPremiumTitle;

  /// No description provided for @avatarPremiumBody.
  ///
  /// In en, this message translates to:
  /// **'These need Premium: {items}. You can also save your avatar without them.'**
  String avatarPremiumBody(String items);

  /// No description provided for @avatarPremiumSee.
  ///
  /// In en, this message translates to:
  /// **'See Premium'**
  String get avatarPremiumSee;

  /// No description provided for @avatarPremiumTakeOff.
  ///
  /// In en, this message translates to:
  /// **'Take them off'**
  String get avatarPremiumTakeOff;

  /// No description provided for @premiumPointAvatar.
  ///
  /// In en, this message translates to:
  /// **'All hair styles and clothes for your avatar'**
  String get premiumPointAvatar;

  /// No description provided for @robotWave.
  ///
  /// In en, this message translates to:
  /// **'Wave'**
  String get robotWave;

  /// No description provided for @robotDance.
  ///
  /// In en, this message translates to:
  /// **'Dance'**
  String get robotDance;

  /// No description provided for @robotJump.
  ///
  /// In en, this message translates to:
  /// **'Jump'**
  String get robotJump;

  /// No description provided for @robotSpin.
  ///
  /// In en, this message translates to:
  /// **'Spin'**
  String get robotSpin;

  /// No description provided for @robotLove.
  ///
  /// In en, this message translates to:
  /// **'Send love'**
  String get robotLove;

  /// No description provided for @mentorHello.
  ///
  /// In en, this message translates to:
  /// **'Hello! Here\'s what I noticed this week.'**
  String get mentorHello;

  /// No description provided for @mentorGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hey {name}! Here\'s what I noticed this week.'**
  String mentorGreeting(String name);

  /// No description provided for @mentorQuietWeek.
  ///
  /// In en, this message translates to:
  /// **'You have not written anything this week yet.'**
  String get mentorQuietWeek;

  /// No description provided for @mentorRecorded.
  ///
  /// In en, this message translates to:
  /// **'You wrote on {done} of {total} days.'**
  String mentorRecorded(int done, int total);

  /// No description provided for @mentorLearned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You learned something new once.} other{You learned something new {count} times.}}'**
  String mentorLearned(int count);

  /// No description provided for @mentorAchieved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You reached 1 goal.} other{You reached {count} goals.}}'**
  String mentorAchieved(int count);

  /// No description provided for @mentorMood.
  ///
  /// In en, this message translates to:
  /// **'Most days felt {feeling}.'**
  String mentorMood(String feeling);

  /// No description provided for @mentorHard.
  ///
  /// In en, this message translates to:
  /// **'It was a hard week. Try to take more breaks.'**
  String get mentorHard;

  /// No description provided for @mentorImproveQuestion.
  ///
  /// In en, this message translates to:
  /// **'What could I do better next week?'**
  String get mentorImproveQuestion;

  /// No description provided for @mentorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The mentor is not available right now. Try again later'**
  String get mentorUnavailable;

  /// No description provided for @mentorTooLittle.
  ///
  /// In en, this message translates to:
  /// **'I know too little about you yet. Write a few entries first, then ask me again.'**
  String get mentorTooLittle;

  /// No description provided for @mentorSources.
  ///
  /// In en, this message translates to:
  /// **'From your diary'**
  String get mentorSources;

  /// No description provided for @mentorEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry {number}'**
  String mentorEntry(int number);

  /// No description provided for @mentorAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask your mentor'**
  String get mentorAsk;

  /// No description provided for @mentorSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get mentorSend;

  /// No description provided for @mentorNote.
  ///
  /// In en, this message translates to:
  /// **'Answers come from an AI that reads your entries. It can be wrong, and it does not replace a doctor or therapist. This talk is not saved.'**
  String get mentorNote;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumTitle;

  /// No description provided for @premiumBadge.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get premiumBadge;

  /// No description provided for @premiumSaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your life story as a book to print or give away'**
  String get premiumSaveBody;

  /// No description provided for @premiumLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your plan'**
  String get premiumLoadError;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'You have Premium'**
  String get premiumActive;

  /// No description provided for @premiumUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String premiumUntil(String date);

  /// No description provided for @premiumForever.
  ///
  /// In en, this message translates to:
  /// **'Without an end date'**
  String get premiumForever;

  /// No description provided for @premiumOffer.
  ///
  /// In en, this message translates to:
  /// **'Hold your life story in your hands'**
  String get premiumOffer;

  /// No description provided for @premiumPointFile.
  ///
  /// In en, this message translates to:
  /// **'Save your whole book as a PDF'**
  String get premiumPointFile;

  /// No description provided for @premiumPointPhotos.
  ///
  /// In en, this message translates to:
  /// **'With your photos in it'**
  String get premiumPointPhotos;

  /// No description provided for @premiumPointPrint.
  ///
  /// In en, this message translates to:
  /// **'Ready to print or give away'**
  String get premiumPointPrint;

  /// No description provided for @premiumFree.
  ///
  /// In en, this message translates to:
  /// **'Writing, reading your book and downloading your own data stay free.'**
  String get premiumFree;

  /// No description provided for @premiumTestBuy.
  ///
  /// In en, this message translates to:
  /// **'Try a test purchase'**
  String get premiumTestBuy;

  /// No description provided for @premiumTestNote.
  ///
  /// In en, this message translates to:
  /// **'This development version does not charge any money.'**
  String get premiumTestNote;

  /// No description provided for @premiumSoon.
  ///
  /// In en, this message translates to:
  /// **'Premium cannot be bought yet'**
  String get premiumSoon;

  /// No description provided for @premiumSoonBody.
  ///
  /// In en, this message translates to:
  /// **'The app stores are not connected yet.'**
  String get premiumSoonBody;

  /// No description provided for @premiumOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'This purchase belongs to another Beyond Diary account'**
  String get premiumOtherAccount;

  /// No description provided for @premiumNeeded.
  ///
  /// In en, this message translates to:
  /// **'Saving your book needs Premium'**
  String get premiumNeeded;

  /// No description provided for @bookFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your book as a PDF'**
  String get bookFileTitle;

  /// No description provided for @bookFileBody.
  ///
  /// In en, this message translates to:
  /// **'All chapters with their photos, ready to print.'**
  String get bookFileBody;

  /// No description provided for @bookCoverTitle.
  ///
  /// In en, this message translates to:
  /// **'My Life Story'**
  String get bookCoverTitle;

  /// No description provided for @bookFileMake.
  ///
  /// In en, this message translates to:
  /// **'Make my PDF'**
  String get bookFileMake;

  /// No description provided for @bookWorking.
  ///
  /// In en, this message translates to:
  /// **'Your pages are being put together. Keep this page open.'**
  String get bookWorking;

  /// No description provided for @bookReady.
  ///
  /// In en, this message translates to:
  /// **'Your book is ready'**
  String get bookReady;

  /// No description provided for @exportWorking.
  ///
  /// In en, this message translates to:
  /// **'This can take a minute. Keep this page open.'**
  String get exportWorking;

  /// No description provided for @exportReady.
  ///
  /// In en, this message translates to:
  /// **'Your file is ready'**
  String get exportReady;

  /// No description provided for @exportSave.
  ///
  /// In en, this message translates to:
  /// **'Save or share'**
  String get exportSave;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be made. Try again'**
  String get exportFailed;

  /// No description provided for @exportSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be saved'**
  String get exportSaveFailed;

  /// No description provided for @dataTitle.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get dataTitle;

  /// No description provided for @dataBody.
  ///
  /// In en, this message translates to:
  /// **'One file with all your entries, your original words, milestones, book, photos and recordings.'**
  String get dataBody;

  /// No description provided for @dataWarning.
  ///
  /// In en, this message translates to:
  /// **'Anyone who has the file can read your diary. Keep it in a safe place.'**
  String get dataWarning;

  /// No description provided for @dataMake.
  ///
  /// In en, this message translates to:
  /// **'Prepare my file'**
  String get dataMake;

  /// No description provided for @dataBook.
  ///
  /// In en, this message translates to:
  /// **'I want my book as a PDF'**
  String get dataBook;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes your account for good. Nobody can bring it back.'**
  String get deleteBody;

  /// No description provided for @deletePointDiary.
  ///
  /// In en, this message translates to:
  /// **'All entries, recordings, photos and letters are deleted.'**
  String get deletePointDiary;

  /// No description provided for @deletePointBook.
  ///
  /// In en, this message translates to:
  /// **'Your book, badges and streak are deleted.'**
  String get deletePointBook;

  /// No description provided for @deletePointStore.
  ///
  /// In en, this message translates to:
  /// **'A paid subscription does not end by itself. Cancel it in the app store.'**
  String get deletePointStore;

  /// No description provided for @deleteUnderstood.
  ///
  /// In en, this message translates to:
  /// **'I understand that everything is deleted'**
  String get deleteUnderstood;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAction;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete everything?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This is the last step. It cannot be undone.'**
  String get deleteConfirmBody;

  /// No description provided for @homeExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore your story'**
  String get homeExplore;

  /// No description provided for @timeMachineTitle.
  ///
  /// In en, this message translates to:
  /// **'Time machine'**
  String get timeMachineTitle;

  /// No description provided for @timeMachineBody.
  ///
  /// In en, this message translates to:
  /// **'See what you wrote on the same day in other years.'**
  String get timeMachineBody;

  /// No description provided for @timeMachineDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get timeMachineDay;

  /// No description provided for @timeMachineEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this day yet'**
  String get timeMachineEmpty;

  /// No description provided for @timeMachineEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Write today, and next year this page remembers it.'**
  String get timeMachineEmptyBody;

  /// No description provided for @lettersTitle.
  ///
  /// In en, this message translates to:
  /// **'Future letters'**
  String get lettersTitle;

  /// No description provided for @lettersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your letters'**
  String get lettersLoadError;

  /// No description provided for @lettersEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write to your future self'**
  String get lettersEmpty;

  /// No description provided for @lettersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Choose the day on which the letter opens.'**
  String get lettersEmptyBody;

  /// No description provided for @letterWrite.
  ///
  /// In en, this message translates to:
  /// **'Write a letter'**
  String get letterWrite;

  /// No description provided for @letterTitle.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get letterTitle;

  /// No description provided for @letterReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to open'**
  String get letterReady;

  /// No description provided for @letterOpens.
  ///
  /// In en, this message translates to:
  /// **'Opens on {date}'**
  String letterOpens(String date);

  /// No description provided for @letterWritten.
  ///
  /// In en, this message translates to:
  /// **'Written on {date}'**
  String letterWritten(String date);

  /// No description provided for @letterEarlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Open it early?'**
  String get letterEarlyTitle;

  /// No description provided for @letterEarlyBody.
  ///
  /// In en, this message translates to:
  /// **'You wanted to read this letter on {date}.'**
  String letterEarlyBody(String date);

  /// No description provided for @letterEarlyOpen.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get letterEarlyOpen;

  /// No description provided for @letterLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not open this letter'**
  String get letterLoadError;

  /// No description provided for @letterDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this letter?'**
  String get letterDeleteTitle;

  /// No description provided for @letterDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Nobody can bring it back.'**
  String get letterDeleteBody;

  /// No description provided for @letterField.
  ///
  /// In en, this message translates to:
  /// **'Dear future me'**
  String get letterField;

  /// No description provided for @letterDate.
  ///
  /// In en, this message translates to:
  /// **'Opens on'**
  String get letterDate;

  /// No description provided for @letterSeal.
  ///
  /// In en, this message translates to:
  /// **'Seal the letter'**
  String get letterSeal;

  /// No description provided for @letterSealed.
  ///
  /// In en, this message translates to:
  /// **'Your letter is waiting for you'**
  String get letterSealed;

  /// No description provided for @letterFuture.
  ///
  /// In en, this message translates to:
  /// **'Choose a day in the future'**
  String get letterFuture;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share highlights'**
  String get shareTitle;

  /// No description provided for @shareBody.
  ///
  /// In en, this message translates to:
  /// **'Choose the moments you want to share. Only the first sentence of each is used.'**
  String get shareBody;

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Share} =1{Share 1 moment} other{Share {count} moments}}'**
  String shareAction(int count);

  /// No description provided for @shareLimit.
  ///
  /// In en, this message translates to:
  /// **'You can share {count} at once'**
  String shareLimit(int count);

  /// No description provided for @recapLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your moments'**
  String get recapLoadError;

  /// No description provided for @recapEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your story is just starting'**
  String get recapEmpty;

  /// No description provided for @recapEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Save a few entries first. Your best moments then appear here.'**
  String get recapEmptyBody;

  /// No description provided for @movieTitle.
  ///
  /// In en, this message translates to:
  /// **'Life movie'**
  String get movieTitle;

  /// No description provided for @moviePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous scene'**
  String get moviePrevious;

  /// No description provided for @movieNext.
  ///
  /// In en, this message translates to:
  /// **'Next scene'**
  String get movieNext;

  /// No description provided for @movieEnd.
  ///
  /// In en, this message translates to:
  /// **'To be continued'**
  String get movieEnd;

  /// No description provided for @movieEndBody.
  ///
  /// In en, this message translates to:
  /// **'Every day you write adds a scene.'**
  String get movieEndBody;

  /// No description provided for @movieAgain.
  ///
  /// In en, this message translates to:
  /// **'Watch again'**
  String get movieAgain;

  /// No description provided for @podcastTitle.
  ///
  /// In en, this message translates to:
  /// **'My podcast'**
  String get podcastTitle;

  /// No description provided for @podcastBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone reads your moments aloud. Tap one to start there.'**
  String get podcastBody;

  /// No description provided for @podcastNoVoice.
  ///
  /// In en, this message translates to:
  /// **'This device has no voice for reading aloud'**
  String get podcastNoVoice;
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
