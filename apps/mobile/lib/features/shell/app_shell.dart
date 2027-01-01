import 'dart:async';

import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/features/settings/preferences.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Holds the four main tabs and the central add button.
class AppShell extends ConsumerWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  /// Tapping the open tab again returns it to its first page.
  void _open(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Brings the user's saved theme to a new phone. Failing is harmless.
    ref.listen(preferencesProvider, (_, _) {});
    // A new account makes its avatar and its choices first.
    if (ref.watch(
      profileProvider.select((profile) => profile.value?.setupDone == false),
    )) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.setup);
      });
      return const Scaffold(body: AppStatusView.loading());
    }
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    Widget tab(
      int index,
      String label,
      IconData icon,
      IconData selected, [
      Widget? picture,
    ]) => Expanded(
      child: _Tab(
        label: label,
        picture: picture,
        icon: index == shell.currentIndex ? selected : icon,
        selected: index == shell.currentIndex,
        onTap: () => _open(index),
      ),
    );

    return PopScope(
      // Back goes to Home first, then leaves the app.
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(0);
      },
      child: Scaffold(
        body: _TabChange(index: shell.currentIndex, child: shell),
        bottomNavigationBar: Material(
          color: c.surface,
          shape: Border(top: BorderSide(color: c.border)),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  tab(0, l10n.navHome, AppIcons.home, AppIcons.homeSelected),
                  tab(
                    1,
                    l10n.navJournal,
                    AppIcons.journal,
                    AppIcons.journalSelected,
                  ),
                  Expanded(child: _AddButton(label: l10n.navAdd)),
                  tab(2, l10n.navBook, AppIcons.book, AppIcons.bookSelected),
                  tab(
                    3,
                    l10n.navProfile,
                    AppIcons.profile,
                    AppIcons.profileSelected,
                    const _Me(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A short fade and rise when another tab opens.
class _TabChange extends StatefulWidget {
  const _TabChange({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_TabChange> createState() => _TabChangeState();
}

class _TabChangeState extends State<_TabChange>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1,
  );
  late final _progress = _controller.drive(
    CurveTween(curve: Curves.easeOutCubic),
  );

  @override
  void didUpdateWidget(_TabChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0.2);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _progress,
    child: SlideTransition(
      position: _progress.drive(
        Tween(begin: const Offset(0, 0.015), end: Offset.zero),
      ),
      child: widget.child,
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.picture,
  });

  final String label;

  /// Instead of the icon.
  final Widget? picture;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? context.colors.brandText
        : context.colors.textSecondary;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkResponse(
          onTap: onTap,
          radius: 40,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (picture case final picture?)
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.colors.levelSurface,
                      border: Border.all(
                        color: color,
                        width: selected ? 2.4 : 1.2,
                      ),
                    ),
                    child: ClipOval(child: picture),
                  )
                else
                  Icon(icon, color: color),
                const SizedBox(height: 2),
                // Five labels share one row, so growth is limited here. The
                // full label is still read aloud.
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.3),
                  style: context.text.labelSmall?.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The head of the user's own character.
class _Me extends ConsumerWidget {
  const _Me();

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AvatarPicture(ref.watch(userAvatarProvider), part: AvatarPicture.head);
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      // Without this the bar would grow to the full screen height.
      heightFactor: 1,
      child: Tooltip(
        message: label,
        child: Semantics(
          button: true,
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: c.brandGradient,
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  unawaited(HapticFeedback.lightImpact());
                  context.push(AppRoutes.capture);
                },
                child: Icon(AppIcons.add, color: c.onBrand, size: 28),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
