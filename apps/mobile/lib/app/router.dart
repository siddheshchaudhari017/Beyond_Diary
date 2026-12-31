import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/features/auth/presentation/log_in_page.dart';
import 'package:beyond_diary/features/auth/presentation/reset_password_page.dart';
import 'package:beyond_diary/features/auth/presentation/sign_up_page.dart';
import 'package:beyond_diary/features/auth/presentation/verify_email_page.dart';
import 'package:beyond_diary/features/capture/capture.dart';
import 'package:beyond_diary/features/capture/capture_page.dart';
import 'package:beyond_diary/features/capture/preview_page.dart';
import 'package:beyond_diary/features/capture/voice_page.dart';
import 'package:beyond_diary/features/capture/write_page.dart';
import 'package:beyond_diary/features/gallery/gallery_page.dart';
import 'package:beyond_diary/features/home/home_page.dart';
import 'package:beyond_diary/features/journal/entry_page.dart';
import 'package:beyond_diary/features/journal/journal_pages.dart';
import 'package:beyond_diary/features/onboarding/onboarding_page.dart';
import 'package:beyond_diary/features/profile/edit_profile_page.dart';
import 'package:beyond_diary/features/profile/profile_page.dart';
import 'package:beyond_diary/features/progress/progress_pages.dart';
import 'package:beyond_diary/features/settings/info_pages.dart';
import 'package:beyond_diary/features/settings/reminder_page.dart';
import 'package:beyond_diary/features/settings/settings_page.dart';
import 'package:beyond_diary/features/shell/app_shell.dart';
import 'package:beyond_diary/features/shell/section_pending_page.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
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

  static const signUp = '/sign-up';
  static const logIn = '/log-in';
  static const resetPassword = '/reset-password';
  static const verifyEmail = '/verify-email';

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
        AuthState.guest when !ref.read(onboardingProvider).seen =>
          state.matchedLocation == AppRoutes.welcome ? null : AppRoutes.welcome,
        AuthState.guest when !isGuestPage => AppRoutes.signUp,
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
                builder: (context, _) => SectionPendingPage(
                  title: AppLocalizations.of(context).navBook,
                  art: context.colors.nightAccents
                      ? AppArt.bookCoverDark
                      : AppArt.bookCover,
                  heading: AppLocalizations.of(context).bookEmptyTitle,
                  body: AppLocalizations.of(context).bookEmptyBody,
                ),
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
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const OnboardingPage(),
      ),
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
