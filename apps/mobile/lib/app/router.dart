import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/features/auth/presentation/log_in_page.dart';
import 'package:beyond_diary/features/auth/presentation/reset_password_page.dart';
import 'package:beyond_diary/features/auth/presentation/sign_up_page.dart';
import 'package:beyond_diary/features/auth/presentation/verify_email_page.dart';
import 'package:beyond_diary/features/avatar/avatar_page.dart';
import 'package:beyond_diary/features/avatar/setup_pages.dart';
import 'package:beyond_diary/features/book/book_pages.dart';
import 'package:beyond_diary/features/capture/capture.dart';
import 'package:beyond_diary/features/capture/capture_page.dart';
import 'package:beyond_diary/features/capture/preview_page.dart';
import 'package:beyond_diary/features/capture/voice_page.dart';
import 'package:beyond_diary/features/capture/write_page.dart';
import 'package:beyond_diary/features/gallery/gallery_page.dart';
import 'package:beyond_diary/features/home/home_page.dart';
import 'package:beyond_diary/features/insights/insights_pages.dart';
import 'package:beyond_diary/features/journal/entry_page.dart';
import 'package:beyond_diary/features/journal/journal_pages.dart';
import 'package:beyond_diary/features/magical/magical_pages.dart';
import 'package:beyond_diary/features/magical/recap_pages.dart';
import 'package:beyond_diary/features/onboarding/onboarding_page.dart';
import 'package:beyond_diary/features/premium/premium_page.dart';
import 'package:beyond_diary/features/profile/edit_profile_page.dart';
import 'package:beyond_diary/features/profile/profile_page.dart';
import 'package:beyond_diary/features/progress/progress_pages.dart';
import 'package:beyond_diary/features/search/search_page.dart';
import 'package:beyond_diary/features/settings/delete_account_page.dart';
import 'package:beyond_diary/features/settings/info_pages.dart';
import 'package:beyond_diary/features/settings/reminder_page.dart';
import 'package:beyond_diary/features/settings/settings_page.dart';
import 'package:beyond_diary/features/shell/app_shell.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRoutes {
  static const home = '/home';
  static const journal = '/journal';
  static const book = '/book';
  static const profile = '/profile';
  static const capture = '/capture';
  static const captureText = '/capture/text';
  static const captureVoice = '/capture/voice';
  static const capturePreview = '/capture/preview';
  static const captureSaved = '/capture/saved';

  static String entry(String id) => '/entry/$id';
  static String entryEdit(String id) => '/entry/$id/edit';
  static const calendar = '/calendar';
  static const milestones = '/milestones';
  static const streak = '/streak';
  static const achievements = '/achievements';

  static const search = '/search';
  static const reader = '/read';
  static String chapterEdit(String id) => '/chapter/$id/edit';
  static const insights = '/insights';
  static const mood = '/mood';
  static const mentor = '/mentor';
  static const premium = '/premium';
  static const exportData = '/settings/export';
  static const deleteAccount = '/settings/delete-account';
  static const timeMachine = '/time-machine';
  static const letters = '/letters';
  static const letterNew = '/letters/new';
  static String letter(String id) => '/letters/$id';
  static const movie = '/movie';
  static const podcast = '/podcast';
  static const shareHighlights = '/share';

  static const signUp = '/sign-up';
  static const logIn = '/log-in';
  static const resetPassword = '/reset-password';
  static const verifyEmail = '/verify-email';

  /// The first steps of a new account.
  static const setup = '/setup/avatar';
  static const setupPreferences = '/setup/preferences';
  static const setupReady = '/setup/ready';
  static const avatar = '/avatar';

  static const welcome = '/welcome';

  static const settings = '/settings';
  static const reminder = '/settings/reminder';
  static const privacy = '/settings/privacy';
  static const help = '/settings/help';
  static const about = '/settings/about';
  static const editProfile = '/edit-profile';

  /// Open to people who are not signed in. Everything else is private.
  static const _guest = {welcome, signUp, logIn, resetPassword};

  /// Development builds only.
  static const gallery = '/gallery';
}

/// Goes back, or to [home] when the page was opened by its address.
void leave(BuildContext context, String home) =>
    context.canPop() ? context.pop() : context.go(home);

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ValueNotifier(ref.read(authControllerProvider));
  ref
    ..listen(authControllerProvider, (_, next) => auth.value = next)
    ..onDispose(auth.dispose);
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: auth,
    redirect: (_, state) {
      final isGuestPage = AppRoutes._guest.contains(state.matchedLocation);
      return switch (auth.value) {
        // Also when the address names another page, such as /sign-up.
        AuthState.guest || AuthState.loggedOut
            when !ref.read(onboardingProvider).seen =>
          state.matchedLocation == AppRoutes.welcome ? null : AppRoutes.welcome,
        AuthState.guest when !isGuestPage => AppRoutes.signUp,
        AuthState.loggedOut ||
        AuthState.signedOut when !isGuestPage => AppRoutes.logIn,
        AuthState.registered when isGuestPage => AppRoutes.verifyEmail,
        AuthState.signedIn when isGuestPage => AppRoutes.home,
        _ => null,
      };
    },
    // An unknown link opens Home instead of an error page.
    onException: (_, _, router) => router.go(AppRoutes.home),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.journal,
                builder: (_, _) => const JournalPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.book,
                builder: (_, _) => const BookPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, _) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: AppRoutes.capture, builder: (_, _) => const CapturePage()),
      GoRoute(
        path: AppRoutes.captureText,
        builder: (_, state) => WritePage(
          prompt: Prompt.values
              .asNameMap()[state.uri.queryParameters['prompt']],
        ),
      ),
      GoRoute(
        path: AppRoutes.captureVoice,
        builder: (_, _) => const VoicePage(),
      ),
      GoRoute(
        path: AppRoutes.capturePreview,
        redirect: (_, _) async => (await ref.read(draftProvider.future)).isBlank
            ? AppRoutes.capture
            : null,
        builder: (_, _) => const PreviewPage(),
      ),
      GoRoute(
        path: AppRoutes.captureSaved,
        builder: (_, state) => EntrySavedPage(state.extra as SavedEntry?),
      ),
      GoRoute(
        path: '/entry/:id',
        builder: (_, state) => EntryPage(state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) => EditEntryPage(state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.calendar,
        builder: (_, _) => const CalendarPage(),
      ),
      GoRoute(
        path: AppRoutes.milestones,
        builder: (_, _) => const MilestonesPage(),
      ),
      GoRoute(path: AppRoutes.streak, builder: (_, _) => const StreakPage()),
      GoRoute(
        path: AppRoutes.achievements,
        builder: (_, _) => const AchievementsPage(),
      ),
      GoRoute(path: AppRoutes.search, builder: (_, _) => const SearchPage()),
      GoRoute(path: AppRoutes.reader, builder: (_, _) => const ReaderPage()),
      GoRoute(
        path: AppRoutes.insights,
        builder: (_, _) => const InsightsPage(),
      ),
      GoRoute(path: AppRoutes.mood, builder: (_, _) => const MoodPage()),
      GoRoute(path: AppRoutes.mentor, builder: (_, _) => const MentorPage()),
      GoRoute(path: AppRoutes.premium, builder: (_, _) => const PremiumPage()),
      GoRoute(
        path: AppRoutes.exportData,
        builder: (_, _) => const ExportDataPage(),
      ),
      GoRoute(
        path: AppRoutes.deleteAccount,
        builder: (_, _) => const DeleteAccountPage(),
      ),
      GoRoute(
        path: AppRoutes.timeMachine,
        builder: (_, _) => const TimeMachinePage(),
      ),
      GoRoute(path: AppRoutes.letters, builder: (_, _) => const LettersPage()),
      GoRoute(
        path: AppRoutes.letterNew,
        builder: (_, _) => const WriteLetterPage(),
      ),
      GoRoute(path: AppRoutes.movie, builder: (_, _) => const MoviePage()),
      GoRoute(path: AppRoutes.podcast, builder: (_, _) => const PodcastPage()),
      GoRoute(
        path: AppRoutes.shareHighlights,
        builder: (_, _) => const ShareHighlightsPage(),
      ),
      GoRoute(
        path: '/letters/:id',
        builder: (_, state) => LetterPage(state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/chapter/:id/edit',
        builder: (_, state) => EditChapterPage(state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.setup,
        builder: (_, _) => const AvatarPage(setup: true),
      ),
      GoRoute(
        path: AppRoutes.setupPreferences,
        builder: (_, _) => const SetupPreferencesPage(),
      ),
      GoRoute(
        path: AppRoutes.setupReady,
        builder: (_, _) => const SetupReadyPage(),
      ),
      GoRoute(path: AppRoutes.avatar, builder: (_, _) => const AvatarPage()),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.reminder,
        builder: (_, _) => const ReminderPage(),
      ),
      GoRoute(path: AppRoutes.privacy, builder: (_, _) => const PrivacyPage()),
      GoRoute(path: AppRoutes.help, builder: (_, _) => const HelpPage()),
      GoRoute(path: AppRoutes.about, builder: (_, _) => const AboutPage()),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (_, _) => const EditProfilePage(),
      ),
      GoRoute(path: AppRoutes.signUp, builder: (_, _) => const SignUpPage()),
      GoRoute(path: AppRoutes.logIn, builder: (_, _) => const LogInPage()),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (_, _) => const ResetPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (_, _) => const VerifyEmailPage(),
      ),
      if (!kReleaseMode)
        GoRoute(
          path: AppRoutes.gallery,
          builder: (_, _) => const GalleryPage(),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
