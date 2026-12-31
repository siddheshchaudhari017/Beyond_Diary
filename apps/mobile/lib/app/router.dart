import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/features/gallery/gallery_page.dart';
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

  /// Development builds only.
  static const gallery = '/gallery';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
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
                builder: (context, _) => SectionPendingPage(
                  title: AppLocalizations.of(context).navHome,
                  icon: AppIcons.home,
                  actionLabel: AppLocalizations.of(context).openGallery,
                  onAction: kReleaseMode
                      ? null
                      : () => context.push(AppRoutes.gallery),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.journal,
                builder: (context, _) => SectionPendingPage(
                  title: AppLocalizations.of(context).navJournal,
                  icon: AppIcons.journal,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.book,
                builder: (context, _) => SectionPendingPage(
                  title: AppLocalizations.of(context).navBook,
                  icon: AppIcons.book,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, _) => SectionPendingPage(
                  title: AppLocalizations.of(context).navProfile,
                  icon: AppIcons.profile,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.capture,
        builder: (context, _) => SectionPendingPage(
          title: AppLocalizations.of(context).navAdd,
          icon: AppIcons.add,
        ),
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
