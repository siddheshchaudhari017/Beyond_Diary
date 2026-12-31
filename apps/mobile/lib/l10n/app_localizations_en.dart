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
  String get bookEmptyTitle => 'Your life story';

  @override
  String get bookEmptyBody =>
      'Your entries will grow into chapters here. The book is not built yet.';

  @override
  String get themeLight => 'Light';

  @override
  String get stateOff => 'Off';

  @override
  String get homeToday => 'Today\'s progress';

  @override
  String homeLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries logged',
      one: '1 entry logged',
    );
    return '$_temp0';
  }

  @override
  String get homeNothingToday => 'Nothing written yet today';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLoadError => 'Could not load your settings';

  @override
  String get reminderTitle => 'Daily reminder';

  @override
  String get reminderDaily => 'Remind me every day';

  @override
  String get reminderTime => 'Time';

  @override
  String get reminderPush => 'Phone notification';

  @override
  String get reminderEmail => 'Email';

  @override
  String get reminderNotSentYet =>
      'Your choices are saved now. Sending reminders is not built yet.';

  @override
  String get soundTitle => 'Reminder sound';

  @override
  String get soundChime => 'Chime';

  @override
  String get soundDefault => 'Phone default';

  @override
  String get soundSilent => 'Silent';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get privacyTitle => 'Privacy & security';

  @override
  String get privacyAiTitle => 'AI processing';

  @override
  String get privacyAiBody =>
      'What you say or type may be sent to AI providers to turn it into text, find what matters and write your book.';

  @override
  String get privacyStorageTitle => 'Private storage';

  @override
  String get privacyStorageBody =>
      'Your entries, voice and photos are stored in the cloud. Only you can open them in the app.';

  @override
  String get privacyReviewTitle => 'You approve first';

  @override
  String get privacyReviewBody =>
      'You see every entry before it is saved. Your original words are kept beside the polished version.';

  @override
  String get privacyRemindersTitle => 'Reminders';

  @override
  String get privacyRemindersBody =>
      'If you turn them on, reminders can come as a notification or by email.';

  @override
  String get helpTitle => 'Help & support';

  @override
  String get helpCodeTitle => 'The email code does not arrive';

  @override
  String get helpCodeBody =>
      'Check the spam folder and the address on Profile. You can ask for a new code after one minute. A code works for 10 minutes.';

  @override
  String get helpPasswordTitle => 'I forgot my password';

  @override
  String get helpPasswordBody =>
      'Log out, open Log in and choose Forgot password. We send a code to your email. Saving a new password signs out all your phones.';

  @override
  String get helpThemeTitle => 'Changing the colours';

  @override
  String get helpThemeBody =>
      'Open Settings, then Theme. Your choice follows you to a new phone.';

  @override
  String get aboutTitle => 'About us';

  @override
  String get aboutBody =>
      'Speak or write about your day. Beyond Diary turns your days into the story of your life.';

  @override
  String get aboutLicences => 'Open source licences';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get fieldTagline => 'Tagline';

  @override
  String get taglineHint => 'A few words about you';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get onboardingTitle => 'Your life.\nYour story.\nYour legacy.';

  @override
  String get onboardingBody =>
      'Every day you live is a chapter worth remembering.';

  @override
  String get onboardingBegin => 'Let\'s begin';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingCaptureTitle => 'Speak or type';

  @override
  String get onboardingCaptureBody =>
      'Tell the diary about your day in your own words. A minute is enough.';

  @override
  String get onboardingBookTitle => 'Watch your book grow';

  @override
  String get onboardingBookBody =>
      'Your days become chapters of your own biography.';

  @override
  String get onboardingPrivacyTitle => 'Private by design';

  @override
  String get onboardingPrivacyBody =>
      'AI providers process what you say and type.\nYour diary is stored privately in the cloud.\nReminders can come as notifications or email.\nSaving your book as a file needs Premium.';

  @override
  String get onboardingCreate => 'Create account';

  @override
  String get onboardingHaveAccount => 'I already have an account';

  @override
  String onboardingProgress(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get privacyPremiumTitle => 'Your book as a file';

  @override
  String get privacyPremiumBody =>
      'Reading your book in the app is free. Saving or printing it as a file needs Premium.';

  @override
  String get moodGreat => 'Great';

  @override
  String get moodGood => 'Good';

  @override
  String get moodOkay => 'Okay';

  @override
  String get moodNotGood => 'Not good';

  @override
  String get moodTitle => 'Mood tracker';

  @override
  String get moodSummary => 'Mood summary';

  @override
  String get moodTouch => 'Touch a day to see its mood';

  @override
  String moodChart(int count) {
    return 'Mood chart with $count days recorded';
  }

  @override
  String get promptTitle => 'How was your day?';

  @override
  String get promptBody => 'Share the highlights of your day.';

  @override
  String get recordingTitle => 'I\'m listening...';

  @override
  String get recordingBody => 'Speak about your day';

  @override
  String get recordingStopHint => 'Tap the button to stop';

  @override
  String get recordingStop => 'Stop recording';

  @override
  String get previewTitle => 'Preview your entry';

  @override
  String get previewBody => 'Here\'s what we captured';

  @override
  String get previewMood => 'Mood';

  @override
  String get previewCategory => 'Category';

  @override
  String get previewBookmark => 'Add a bookmark?';

  @override
  String get previewSave => 'Save entry';

  @override
  String get timelineTitle => 'Your journey';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarPrevious => 'Previous month';

  @override
  String get calendarNext => 'Next month';

  @override
  String get milestonesTitle => 'Your milestones';

  @override
  String get milestoneUpcoming => 'Upcoming';

  @override
  String get actionSearch => 'Search';

  @override
  String get actionShare => 'Share';

  @override
  String get actionBookmark => 'Bookmark';

  @override
  String get filterAll => 'All';

  @override
  String get periodLabel => 'Period';

  @override
  String get bookChapters => 'Chapters';

  @override
  String get bookPages => 'Pages';

  @override
  String bookCompletion(int percent) {
    return '$percent% complete';
  }

  @override
  String get bookRead => 'Read my book';

  @override
  String chapterNumber(int number) {
    return 'Chapter $number';
  }

  @override
  String get streakTitle => 'Keep the streak!';

  @override
  String get streakPraise => 'You are amazing!';

  @override
  String get streakRewards => 'Rewards';

  @override
  String get stateNotDone => 'Not done';

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get insightsTitle => 'Insights';

  @override
  String get insightsAi => 'AI insight';

  @override
  String get mentorTitle => 'AI mentor';

  @override
  String get mentorImprove => 'Let\'s improve together';

  @override
  String get journalEmptyBody => 'Your entries will appear here, day by day.';

  @override
  String get promptStart => 'Speak or type';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDone => 'Done';

  @override
  String get actionKeep => 'Keep it';

  @override
  String get promptSmile => 'What made you smile today?';

  @override
  String get promptToughest => 'What was the toughest part?';

  @override
  String get promptLearned => 'Did you learn something new?';

  @override
  String get promptChoose => 'How do you want to tell it?';

  @override
  String get promptSpeak => 'Speak';

  @override
  String get promptType => 'Type';

  @override
  String get draftTitle => 'You have an unsaved entry';

  @override
  String draftVoice(String length) {
    return 'Recording, $length';
  }

  @override
  String get draftContinue => 'Continue';

  @override
  String get writeTitle => 'Tell me about your day';

  @override
  String get writeField => 'Your day in your own words';

  @override
  String get writePreview => 'See preview';

  @override
  String get writeEmpty => 'Write a few words first';

  @override
  String get writeSaved => 'Kept on this device until you save it';

  @override
  String get recordingStopMic => 'Tap the mic to stop';

  @override
  String get recordingPaused => 'Paused';

  @override
  String get recordingPausedBody =>
      'Your words are kept. Go on when you are ready.';

  @override
  String get recordingContinue => 'Continue recording';

  @override
  String get recordingFinish => 'Finish';

  @override
  String get recordingLimit =>
      'That is the longest recording. Here is what we captured';

  @override
  String get micDeniedTitle => 'The microphone is off';

  @override
  String get micDeniedBody =>
      'Allow the microphone for Beyond Diary in your phone or browser settings, or type instead.';

  @override
  String get micFailedTitle => 'The recording did not start';

  @override
  String get micFailedBody =>
      'Another app may be using the microphone. Try again, or type instead.';

  @override
  String get typeInstead => 'Type instead';

  @override
  String get thinkingTitle => 'Reading your day...';

  @override
  String get thinkingVoice => 'Turning your voice into words';

  @override
  String get thinkingText => 'Finding what matters';

  @override
  String get thinkingAlmost => 'Almost there';

  @override
  String get previewFailedTitle => 'The preview is not ready';

  @override
  String get previewSilentTitle => 'No words were heard';

  @override
  String get previewSilentBody =>
      'Move closer to the microphone and speak again. Nothing was saved.';

  @override
  String get previewVoiceFailed =>
      'Your voice could not be turned into words right now. The recording is kept, so you can try again later or type instead.';

  @override
  String get previewText => 'Your entry';

  @override
  String get previewFallback =>
      'AI help is not available right now, so these are your own words. You can save them as they are.';

  @override
  String get previewOriginal => 'Your original words';

  @override
  String get previewMilestone => 'Mark as a milestone?';

  @override
  String get previewPhotos => 'Photos';

  @override
  String get previewDiscard => 'Discard entry';

  @override
  String get previewDiscardTitle => 'Discard this entry?';

  @override
  String get previewDiscardBody =>
      'What you said or wrote will be deleted from this device.';

  @override
  String get previewExpired =>
      'This preview is too old. Go back and open it again. Your words are kept.';

  @override
  String get choose => 'Choose';

  @override
  String get photoAdd => 'Add a photo';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoCamera => 'Take a photo';

  @override
  String get photoLibrary => 'Choose a photo';

  @override
  String get photoFailed => 'This photo could not be added';

  @override
  String photoLimit(int count) {
    return 'You can add $count photos';
  }

  @override
  String photoLabel(int number) {
    return 'Photo $number';
  }

  @override
  String get profilePhotoChange => 'Change photo';

  @override
  String get profilePhotoRemove => 'Remove photo';

  @override
  String get savedTitle => 'Saved!';

  @override
  String get savedBody => 'Another page of your story.';

  @override
  String savedXp(int xp) {
    return '+$xp XP';
  }

  @override
  String savedLevel(int level) {
    return 'You reached level $level!';
  }

  @override
  String savedBadge(String name) {
    return 'New badge: $name';
  }

  @override
  String get savedView => 'View entry';

  @override
  String get feelingHappy => 'Happy';

  @override
  String get feelingExcited => 'Excited';

  @override
  String get feelingGrateful => 'Grateful';

  @override
  String get feelingCalm => 'Calm';

  @override
  String get feelingReflective => 'Reflective';

  @override
  String get feelingTired => 'Tired';

  @override
  String get feelingSad => 'Sad';

  @override
  String get feelingStressed => 'Stressed';

  @override
  String get feelingAngry => 'Angry';

  @override
  String get categoryAchievement => 'Achievement';

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get categoryLearning => 'Learning';

  @override
  String get categoryFamily => 'Family';

  @override
  String get categoryWork => 'Work';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryFriends => 'Friends';

  @override
  String get categoryTravel => 'Travel';

  @override
  String get categoryHobbies => 'Hobbies';

  @override
  String get categoryMoney => 'Money';

  @override
  String get journalLoadError => 'Could not load your entries';

  @override
  String get journalMoreError => 'Could not load older entries';

  @override
  String get journalSavedOnly => 'Bookmarks only';

  @override
  String get journalNoSaved => 'No bookmarks yet';

  @override
  String get journalNoSavedBody => 'Bookmark an entry to find it here.';

  @override
  String get journalWrite => 'Write an entry';

  @override
  String get calendarNoEntry => 'No entry on this day';

  @override
  String get calendarHasEntry => 'has an entry';

  @override
  String get entryTitle => 'Entry';

  @override
  String get entryEdit => 'Edit entry';

  @override
  String get entryVoice => 'Your recording';

  @override
  String get entryPlay => 'Play';

  @override
  String get entryPause => 'Pause';

  @override
  String get entryVoiceError => 'The recording could not be played';

  @override
  String get entryDeleteTitle => 'Delete this entry?';

  @override
  String get entryDeleteBody =>
      'Its text, recording, photos and milestone are deleted for good.';

  @override
  String get entryDeleted => 'Entry deleted';

  @override
  String get entryUpdated => 'Entry saved';

  @override
  String get entryLoadError => 'Could not open this entry';

  @override
  String get milestonesEmptyTitle => 'No milestones yet';

  @override
  String get milestonesEmptyBody =>
      'When you save a big moment, it appears here.';

  @override
  String get milestonesLoadError => 'Could not load your milestones';

  @override
  String get progressLoadError => 'Could not load your progress';

  @override
  String get streakStart => 'Write today to start a streak';

  @override
  String streakBest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Best: $count days',
      one: 'Best: 1 day',
    );
    return '$_temp0';
  }

  @override
  String get achievementsOpen => 'All achievements';

  @override
  String get actionUnbookmark => 'Remove bookmark';

  @override
  String get actionClose => 'Close';
}
