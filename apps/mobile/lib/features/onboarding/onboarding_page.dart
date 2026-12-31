import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/night_scope.dart';
import 'package:beyond_diary/core/design/theme_controller.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A phone shows onboarding once per installation. The website shows it at
/// every visit by someone who is not signed in, and again after logging out, as
/// the owner asked (D-45).
final onboardEveryVisitProvider = Provider((_) => kIsWeb);

final onboardingProvider = Provider(Onboarding.new);

class Onboarding {
  Onboarding(this._ref) {
    // Signing in ends the visit, so logging out later starts a new one.
    _ref.listen(authControllerProvider, (_, auth) {
      if (auth.isSignedIn) _seenThisVisit = false;
    });
  }

  static const key = 'onboarded';

  final Ref _ref;
  bool _seenThisVisit = false;

  bool get seen =>
      _seenThisVisit ||
      !_ref.read(onboardEveryVisitProvider) &&
          (_ref.read(sharedPreferencesProvider).getBool(key) ?? false);

  Future<void> finish() {
    _seenThisVisit = true;
    return _ref.read(sharedPreferencesProvider).setBool(key, true);
  }
}

/// Board screen 1, followed by three pages that the boards only hint at with
/// four dots. The last one is the notice about AI and storage that the privacy
/// document requires.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  static const _count = 4;
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    // Jumps when the user has asked for less motion.
    if (AppMotion.quick(context) == Duration.zero) {
      _pages.jumpToPage(_page + 1);
    } else {
      _pages.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _finish(String route) async {
    await ref.read(onboardingProvider).finish();
    if (mounted) context.go(route);
  }

  @override
  Widget build(BuildContext context) =>
      NightScope(always: true, child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final last = _page == _count - 1;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: context.colors.nightSky),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (page) => setState(() => _page = page),
                  children: [
                    _Intro(
                      title: l10n.onboardingTitle,
                      body: l10n.onboardingBody,
                      art: AppArt.campfire,
                      wide: true,
                    ),
                    _Intro(
                      title: l10n.onboardingCaptureTitle,
                      body: l10n.onboardingCaptureBody,
                      art: AppArt.boyThinking,
                    ),
                    _Intro(
                      title: l10n.onboardingBookTitle,
                      body: l10n.onboardingBookBody,
                      art: AppArt.bookCoverDark,
                    ),
                    _Intro(
                      title: l10n.onboardingPrivacyTitle,
                      body: l10n.onboardingPrivacyBody,
                      art: AppArt.robot,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.lg,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.maxContentWidth,
                  ),
                  child: Column(
                    children: [
                      AppButton(
                        label: last
                            ? l10n.onboardingCreate
                            : _page == 0
                            ? l10n.onboardingBegin
                            : l10n.onboardingNext,
                        onPressed: last
                            ? () => _finish(AppRoutes.signUp)
                            : () {
                                _next();
                                return null;
                              },
                      ),
                      if (last)
                        AppButton(
                          label: l10n.onboardingHaveAccount,
                          style: AppButtonStyle.text,
                          onPressed: () => _finish(AppRoutes.logIn),
                        ),
                      const SizedBox(height: AppSpacing.lg),
                      Semantics(
                        label: l10n.onboardingProgress(_page + 1, _count),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < _count; i++)
                              AnimatedContainer(
                                duration: AppMotion.quick(context),
                                width: i == _page ? 20 : 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: i == _page
                                      ? context.colors.brandText
                                      : context.colors.controlBorder,
                                  borderRadius: AppRadii.pill,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.title,
    required this.body,
    required this.art,
    this.wide = false,
  });

  final String title;
  final String body;
  final AppArt art;

  /// The picture fills the width and melts into the sky.
  final bool wide;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, space) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: space.maxHeight),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xxl * 2,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: context.text.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: Text(
                      body,
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            if (wide)
              AppArtwork(
                art,
                width: space.maxWidth.clamp(0, 520),
                fit: BoxFit.fitWidth,
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                child: AppArtwork(art, width: 260, height: 240),
              ),
          ],
        ),
      ),
    ),
  );
}
