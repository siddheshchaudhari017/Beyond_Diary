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
  String get navJournal => 'Journey';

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
  String get motivateFirst => 'Ready to write your first chapter?';

  @override
  String get motivateHard =>
      'The last days were heavy. One line is enough today.';

  @override
  String get motivateHardToday =>
      'That was a hard day. You wrote it down, and that is brave.';

  @override
  String get motivateAchievement => 'You did something great. Be proud of it!';

  @override
  String motivateStreakGoal(int count) {
    return '$count days in a row. That is wonderful!';
  }

  @override
  String get motivateImproving => 'Your days are getting brighter. Keep going!';

  @override
  String get motivateDone => 'Today is safe in your book. Want to add more?';

  @override
  String motivateComeBack(int count) {
    return '$count days without a word. Your story missed you!';
  }

  @override
  String motivateSteady(int count) {
    return 'Today is written. $count days in a row!';
  }

  @override
  String get cheerHard => 'Be kind to yourself';

  @override
  String get cheerAchievement => 'Well done!';

  @override
  String get cheerStreakGoal => 'What a streak!';

  @override
  String get cheerImproving => 'It shows!';

  @override
  String get cheerDone => 'Well done today!';

  @override
  String get cheerComeBack => 'Welcome back!';

  @override
  String get homeProgress => 'Your Progress';

  @override
  String get homeDetails => 'View details';

  @override
  String get homeStreakStart => 'Start one today';

  @override
  String get homeStreakContinue => 'Keep it up!';

  @override
  String get homeWrite => 'Write today\'s entry';

  @override
  String get homeJourney => 'View Journey';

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
      'Your entries grow into chapters here. Write the first one.';

  @override
  String get themeLight => 'Light';

  @override
  String get stateOff => 'Off';

  @override
  String get homeToday => 'Today\'s Goal';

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
      'Email reminders work now. Phone notifications are not connected yet.';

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
  String get journeyTagline =>
      'A visual journey of your life, one memory at a time';

  @override
  String get journeyReadMore => 'Read more';

  @override
  String get journeyToday => 'Today';

  @override
  String get journeyTodayBody =>
      'Nothing written yet today. What will you remember about it?';

  @override
  String get journeyFirstBody =>
      'Your road starts here. Every day you write puts up a new sign.';

  @override
  String get journeySoon => 'Soon';

  @override
  String get journeyStart => 'Start';

  @override
  String get journeyStartTitle => 'This is where it all began';

  @override
  String get journeyStartBody =>
      'You have reached the first day of your diary.';

  @override
  String get journeyBackToNow => 'Back to the newest day';

  @override
  String get journeyLoading => 'Loading earlier days';

  @override
  String get journeySwipe => 'Swipe up for earlier days';

  @override
  String get journeyNextEntry => 'Next entry of this day';

  @override
  String journeyCount(int number, int total) {
    return '$number of $total';
  }

  @override
  String get journeyMemories => 'Total memories';

  @override
  String get journeyMood => 'Overall mood';

  @override
  String journeyMostly(String mood) {
    return 'Mostly $mood';
  }

  @override
  String get journeyMilestone => 'Latest milestone';

  @override
  String get journeyNone => 'None yet';

  @override
  String get flameTouch => 'Touch the fire';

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

  @override
  String get actionSave => 'Save';

  @override
  String get actionHome => 'Go to the start';

  @override
  String get pageCream => 'Cream';

  @override
  String get pageWhite => 'White';

  @override
  String get pageSepia => 'Sepia';

  @override
  String get pageNight => 'Night';

  @override
  String readerPage(int page, int total) {
    return '$page of $total';
  }

  @override
  String get readerContents => 'Contents';

  @override
  String get readerText => 'Text and page colour';

  @override
  String get readerMore => 'More';

  @override
  String get readerPrevious => 'Previous page';

  @override
  String get readerNext => 'Next page';

  @override
  String get readerMarks => 'Bookmarks';

  @override
  String get readerNoMarks =>
      'Open a page and tap the bookmark to find it here.';

  @override
  String get readerSize => 'Text size';

  @override
  String get readerSmaller => 'Smaller text';

  @override
  String get readerLarger => 'Larger text';

  @override
  String get readerColor => 'Page colour';

  @override
  String get bookLoadError => 'Could not open your book';

  @override
  String get bookSave => 'Save as PDF';

  @override
  String get bookUpdating => 'New pages are being written';

  @override
  String get bookCompletionHint =>
      'How much of the last year your diary covers.';

  @override
  String get chapterLoadError => 'Could not open this chapter';

  @override
  String get chapterEdit => 'Edit chapter';

  @override
  String get chapterEditHint =>
      'Your version is never changed by itself. New days get a chapter of their own.';

  @override
  String get chapterTitle => 'Title';

  @override
  String get chapterText => 'Text';

  @override
  String get chapterEmpty => 'Write a title and some text first';

  @override
  String get chapterSaved => 'Chapter saved';

  @override
  String get chapterAgain => 'Write again';

  @override
  String get chapterAgainTitle => 'Write this chapter again?';

  @override
  String get chapterAgainBody =>
      'The chapter is written again from your entries. The present text is replaced.';

  @override
  String get chapterAgainEdited =>
      'You changed this chapter yourself. Your version is replaced by a new one from your entries.';

  @override
  String get chapterAgainStarted => 'The chapter is being written again';

  @override
  String get chapterShareTitle => 'Share this chapter?';

  @override
  String get chapterShareBody =>
      'Its full text goes to the app or person you choose next.';

  @override
  String get searchField => 'What are you looking for?';

  @override
  String get searchGo => 'Start search';

  @override
  String get searchHint => 'Ask in your own words, for example:';

  @override
  String get searchExampleProud => 'When did I feel proud?';

  @override
  String get searchExampleFamily => 'Time with my family';

  @override
  String get searchExampleLearned => 'Something new I learned';

  @override
  String get searchError => 'The search did not work';

  @override
  String get searchNothing => 'Nothing found';

  @override
  String get searchNothingBody => 'Try other words, or fewer of them.';

  @override
  String searchFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries found',
      one: '1 entry found',
    );
    return '$_temp0';
  }

  @override
  String get searchWordsOnly =>
      'Only exact words were compared, because search by meaning is not available right now.';

  @override
  String get periodThisWeek => 'This week';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get periodThisYear => 'This year';

  @override
  String get insightsGlance => 'At a glance';

  @override
  String get insightsRecorded => 'Days recorded';

  @override
  String insightsMostly(String feeling) {
    return 'Mostly $feeling';
  }

  @override
  String get insightsProductive => 'Productive days';

  @override
  String get insightsLearnings => 'New learnings';

  @override
  String insightsSummary(int entries, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: 'You wrote $entries entries',
      one: 'You wrote 1 entry',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 on $_temp1.';
  }

  @override
  String get insightsLoadError => 'Could not load your insights';

  @override
  String get insightsEmpty => 'Nothing to show yet';

  @override
  String get insightsEmptyBody =>
      'Write an entry in this period and its numbers appear here.';

  @override
  String dayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String thingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things',
      one: '1 thing',
    );
    return '$_temp0';
  }

  @override
  String get moodLoadError => 'Could not load your moods';

  @override
  String get moodEmpty => 'No moods in this month';

  @override
  String get moodEmptyBody => 'The mood of every entry you save appears here.';

  @override
  String get moodBetter => 'Your mood is better than last month.';

  @override
  String get moodHarder =>
      'This month feels harder than the last one. Be kind to yourself.';

  @override
  String get moodSame => 'Your mood is about the same as last month.';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionContinue => 'Continue';

  @override
  String setupStep(int step, int count) {
    return 'Step $step of $count';
  }

  @override
  String get setupTitle => 'Make it yours';

  @override
  String get setupBody => 'You can change all of this later in Settings.';

  @override
  String get setupReminderEmail => 'Send it to my email';

  @override
  String get languageHindi => 'हिन्दी (Hindi)';

  @override
  String get languageMarathi => 'मराठी (Marathi)';

  @override
  String get languageNote =>
      'The language of your book. The menus are in English for now.';

  @override
  String readyTitle(String name) {
    return 'You are all set, $name!';
  }

  @override
  String get readyBody =>
      'Your diary is ready. How was your day? Tell it your first memory.';

  @override
  String get readyWrite => 'Add my first entry';

  @override
  String get readyLater => 'Later';

  @override
  String get avatarTitle => 'Who is the hero of your story?';

  @override
  String get avatarBody =>
      'Choose a character. Next you pick the hair, the face and the clothes.';

  @override
  String get avatarMale => 'Male';

  @override
  String get avatarFemale => 'Female';

  @override
  String get avatarEdit => 'Edit avatar';

  @override
  String get avatarCreate => 'Create avatar';

  @override
  String get avatarClose => 'Close';

  @override
  String get avatarUndo => 'Undo';

  @override
  String get avatarRedo => 'Redo';

  @override
  String get avatarSurprise => 'Surprise me';

  @override
  String get avatarSaved => 'Your avatar is saved';

  @override
  String get avatarLoadError => 'Could not load the wardrobe';

  @override
  String get avatarTrying => 'Trying on';

  @override
  String get avatarLeaveTitle => 'Leave without saving?';

  @override
  String get avatarLeaveBody => 'Your changes to the avatar will be lost.';

  @override
  String get avatarLeaveAction => 'Leave';

  @override
  String get avatarTabLooks => 'Avatar';

  @override
  String get avatarTabFashion => 'Fashion';

  @override
  String get avatarPartBody => 'Character';

  @override
  String get avatarPartSkin => 'Skin';

  @override
  String get avatarPartHair => 'Hair style';

  @override
  String get avatarPartEyes => 'Eyes';

  @override
  String get avatarPartBrows => 'Eyebrows';

  @override
  String get avatarPartMouth => 'Mouth';

  @override
  String get avatarPartBeard => 'Beard';

  @override
  String get avatarPartTop => 'Tops';

  @override
  String get avatarPartBottom => 'Bottoms';

  @override
  String get avatarPartShoes => 'Shoes';

  @override
  String get avatarPartGlasses => 'Glasses';

  @override
  String get avatarPartHat => 'Hats';

  @override
  String get avatarPartColour => 'Colour';

  @override
  String avatarItem(String part, String name) {
    return '$part: $name';
  }

  @override
  String avatarPremiumItem(String item) {
    return '$item, Premium';
  }

  @override
  String get avatarPremiumTitle => 'Looking great!';

  @override
  String avatarPremiumBody(String items) {
    return 'These need Premium: $items. You can also save your avatar without them.';
  }

  @override
  String get avatarPremiumSee => 'See Premium';

  @override
  String get avatarPremiumTakeOff => 'Take them off';

  @override
  String get premiumPointAvatar =>
      'All hair styles and clothes for your avatar';

  @override
  String get robotWave => 'Wave';

  @override
  String get robotDance => 'Dance';

  @override
  String get robotJump => 'Jump';

  @override
  String get robotSpin => 'Spin';

  @override
  String get robotLove => 'Send love';

  @override
  String get mentorHello => 'Hello! Here\'s what I noticed this week.';

  @override
  String mentorGreeting(String name) {
    return 'Hey $name! Here\'s what I noticed this week.';
  }

  @override
  String get mentorQuietWeek => 'You have not written anything this week yet.';

  @override
  String mentorRecorded(int done, int total) {
    return 'You wrote on $done of $total days.';
  }

  @override
  String mentorLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You learned something new $count times.',
      one: 'You learned something new once.',
    );
    return '$_temp0';
  }

  @override
  String mentorAchieved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You reached $count goals.',
      one: 'You reached 1 goal.',
    );
    return '$_temp0';
  }

  @override
  String mentorMood(String feeling) {
    return 'Most days felt $feeling.';
  }

  @override
  String get mentorHard => 'It was a hard week. Try to take more breaks.';

  @override
  String get mentorImproveQuestion => 'What could I do better next week?';

  @override
  String get mentorUnavailable =>
      'The mentor is not available right now. Try again later';

  @override
  String get mentorTooLittle =>
      'I know too little about you yet. Write a few entries first, then ask me again.';

  @override
  String get mentorSources => 'From your diary';

  @override
  String mentorEntry(int number) {
    return 'Entry $number';
  }

  @override
  String get mentorAsk => 'Ask your mentor';

  @override
  String get mentorSend => 'Send';

  @override
  String get mentorNote =>
      'Answers come from an AI that reads your entries. It can be wrong, and it does not replace a doctor or therapist. This talk is not saved.';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get premiumSaveBody =>
      'Your life story as a book to print or give away';

  @override
  String get premiumLoadError => 'Could not load your plan';

  @override
  String get premiumActive => 'You have Premium';

  @override
  String premiumUntil(String date) {
    return 'Until $date';
  }

  @override
  String get premiumForever => 'Without an end date';

  @override
  String get premiumOffer => 'Hold your life story in your hands';

  @override
  String get premiumPointFile => 'Save your whole book as a PDF';

  @override
  String get premiumPointPhotos => 'With your photos in it';

  @override
  String get premiumPointPrint => 'Ready to print or give away';

  @override
  String get premiumFree =>
      'Writing, reading your book and downloading your own data stay free.';

  @override
  String get premiumTestBuy => 'Try a test purchase';

  @override
  String get premiumTestNote =>
      'This development version does not charge any money.';

  @override
  String get premiumSoon => 'Premium cannot be bought yet';

  @override
  String get premiumSoonBody => 'The app stores are not connected yet.';

  @override
  String get premiumOtherAccount =>
      'This purchase belongs to another Beyond Diary account';

  @override
  String get premiumNeeded => 'Saving your book needs Premium';

  @override
  String get bookFileTitle => 'Your book as a PDF';

  @override
  String get bookFileBody => 'All chapters with their photos, ready to print.';

  @override
  String get bookCoverTitle => 'My Life Story';

  @override
  String get bookFileMake => 'Make my PDF';

  @override
  String get bookWorking =>
      'Your pages are being put together. Keep this page open.';

  @override
  String get bookReady => 'Your book is ready';

  @override
  String get exportWorking => 'This can take a minute. Keep this page open.';

  @override
  String get exportReady => 'Your file is ready';

  @override
  String get exportSave => 'Save or share';

  @override
  String get exportFailed => 'The file could not be made. Try again';

  @override
  String get exportSaveFailed => 'The file could not be saved';

  @override
  String get dataTitle => 'Download my data';

  @override
  String get dataBody =>
      'One file with all your entries, your original words, milestones, book, photos and recordings.';

  @override
  String get dataWarning =>
      'Anyone who has the file can read your diary. Keep it in a safe place.';

  @override
  String get dataMake => 'Prepare my file';

  @override
  String get dataBook => 'I want my book as a PDF';

  @override
  String get deleteTitle => 'Delete account';

  @override
  String get deleteBody =>
      'This deletes your account for good. Nobody can bring it back.';

  @override
  String get deletePointDiary =>
      'All entries, recordings, photos and letters are deleted.';

  @override
  String get deletePointBook => 'Your book, badges and streak are deleted.';

  @override
  String get deletePointStore =>
      'A paid subscription does not end by itself. Cancel it in the app store.';

  @override
  String get deleteUnderstood => 'I understand that everything is deleted';

  @override
  String get deleteAction => 'Delete my account';

  @override
  String get deleteConfirmTitle => 'Delete everything?';

  @override
  String get deleteConfirmBody => 'This is the last step. It cannot be undone.';

  @override
  String get homeExplore => 'Explore your story';

  @override
  String get timeMachineTitle => 'Time machine';

  @override
  String get timeMachineBody =>
      'See what you wrote on the same day in other years.';

  @override
  String get timeMachineDay => 'Day';

  @override
  String get timeMachineEmpty => 'Nothing on this day yet';

  @override
  String get timeMachineEmptyBody =>
      'Write today, and next year this page remembers it.';

  @override
  String get lettersTitle => 'Future letters';

  @override
  String get lettersLoadError => 'Could not load your letters';

  @override
  String get lettersEmpty => 'Write to your future self';

  @override
  String get lettersEmptyBody => 'Choose the day on which the letter opens.';

  @override
  String get letterWrite => 'Write a letter';

  @override
  String get letterTitle => 'Letter';

  @override
  String get letterReady => 'Ready to open';

  @override
  String letterOpens(String date) {
    return 'Opens on $date';
  }

  @override
  String letterWritten(String date) {
    return 'Written on $date';
  }

  @override
  String get letterEarlyTitle => 'Open it early?';

  @override
  String letterEarlyBody(String date) {
    return 'You wanted to read this letter on $date.';
  }

  @override
  String get letterEarlyOpen => 'Open now';

  @override
  String get letterLoadError => 'Could not open this letter';

  @override
  String get letterDeleteTitle => 'Delete this letter?';

  @override
  String get letterDeleteBody => 'Nobody can bring it back.';

  @override
  String get letterField => 'Dear future me';

  @override
  String get letterDate => 'Opens on';

  @override
  String get letterSeal => 'Seal the letter';

  @override
  String get letterSealed => 'Your letter is waiting for you';

  @override
  String get letterFuture => 'Choose a day in the future';

  @override
  String get shareTitle => 'Share highlights';

  @override
  String get shareBody =>
      'Choose the moments you want to share. Only the first sentence of each is used.';

  @override
  String shareAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Share $count moments',
      one: 'Share 1 moment',
      zero: 'Share',
    );
    return '$_temp0';
  }

  @override
  String shareLimit(int count) {
    return 'You can share $count at once';
  }

  @override
  String get recapLoadError => 'Could not load your moments';

  @override
  String get recapEmpty => 'Your story is just starting';

  @override
  String get recapEmptyBody =>
      'Save a few entries first. Your best moments then appear here.';

  @override
  String get movieTitle => 'Life movie';

  @override
  String get moviePrevious => 'Previous scene';

  @override
  String get movieNext => 'Next scene';

  @override
  String get movieEnd => 'To be continued';

  @override
  String get movieEndBody => 'Every day you write adds a scene.';

  @override
  String get movieAgain => 'Watch again';

  @override
  String get podcastTitle => 'My podcast';

  @override
  String get podcastBody =>
      'Your phone reads your moments aloud. Tap one to start there.';

  @override
  String get podcastNoVoice => 'This device has no voice for reading aloud';
}
