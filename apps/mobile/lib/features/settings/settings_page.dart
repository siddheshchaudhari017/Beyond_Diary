import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_picker.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/features/settings/preferences.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Saves a choice and says so if it could not be saved.
Future<void> saveChoice(
  BuildContext context,
  WidgetRef ref,
  Map<String, Object?> changes,
) async {
  final l10n = AppLocalizations.of(context);
  try {
    await ref.read(preferencesProvider.notifier).change(changes);
  } on ApiException catch (error) {
    if (context.mounted) {
      showAppMessage(
        context,
        error.code == ApiException.offline
            ? l10n.errorOffline
            : l10n.errorUnknown,
      );
    }
  }
}

String themeName(AppLocalizations l10n, AppThemeChoice theme) =>
    switch (theme) {
      AppThemeChoice.light => l10n.themeLight,
      AppThemeChoice.dark => l10n.themeDark,
      AppThemeChoice.cartoon => l10n.themeCartoon,
    };

Map<ReminderSound, String> soundNames(AppLocalizations l10n) => {
  ReminderSound.chime: l10n.soundChime,
  ReminderSound.standard: l10n.soundDefault,
  ReminderSound.silent: l10n.soundSilent,
};

Map<String, String> languageNames(AppLocalizations l10n) => {
  'en': l10n.languageEnglish,
  'hi': l10n.languageHindi,
  'mr': l10n.languageMarathi,
};

/// Shows [builder] once the saved choices have loaded.
class PreferencesView extends ConsumerWidget {
  const PreferencesView({required this.builder, super.key});

  final Widget Function(Preferences preferences) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(preferencesProvider)) {
      AsyncValue(:final value?) => builder(value),
      AsyncValue(hasError: true) => AppStatusView.error(
        title: l10n.settingsLoadError,
        body: l10n.errorOffline,
        onRetry: () async {
          try {
            ref.invalidate(preferencesProvider);
            await ref.read(preferencesProvider.future);
          } on Object {
            // The error view stays on screen.
          }
        },
      ),
      _ => const AppStatusView.loading(),
    };
  }
}

/// Board screen 17. Backup and sync has no row, because everything is
/// already stored on the server (D-44).
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    Future<void> pick<T>(
      String title,
      Map<T, String> options,
      T selected,
      Map<String, Object?> Function(T) changes,
    ) async {
      final choice = await showAppPicker(
        context,
        title: title,
        options: options,
        selected: selected,
      );
      if (choice == null || choice == selected || !context.mounted) return;
      await saveChoice(context, ref, changes(choice));
    }

    Widget open(IconData icon, String label, String path) =>
        AppListRow(icon: icon, label: label, onTap: () => context.push(path));

    return AppPage(
      title: l10n.settingsTitle,
      children: [
        PreferencesView(
          builder: (saved) {
            final sounds = soundNames(l10n);
            final languages = languageNames(l10n);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppListRow(
                  icon: AppIcons.reminder,
                  label: l10n.reminderTitle,
                  value: saved.reminderTime?.format(context) ?? l10n.stateOff,
                  onTap: () => context.push(AppRoutes.reminder),
                ),
                const Divider(),
                AppListRow(
                  icon: AppIcons.sound,
                  label: l10n.soundTitle,
                  value: sounds[saved.reminderSound],
                  onTap: () => pick(
                    l10n.soundTitle,
                    sounds,
                    saved.reminderSound,
                    (sound) => {'reminderSound': sound.code},
                  ),
                ),
                const Divider(),
                AppListRow(
                  icon: AppIcons.language,
                  label: l10n.languageTitle,
                  value: languages[saved.language],
                  onTap: () => pick(
                    l10n.languageTitle,
                    languages,
                    saved.language,
                    (code) => {'language': code},
                  ),
                ),
                const Divider(),
                AppListRow(
                  icon: AppIcons.theme,
                  label: l10n.themeLabel,
                  value: themeName(l10n, saved.theme),
                  onTap: () => pick(
                    l10n.themeLabel,
                    {
                      for (final theme in AppThemeChoice.values)
                        theme: themeName(l10n, theme),
                    },
                    saved.theme,
                    (theme) => {'theme': theme.name},
                  ),
                ),
              ],
            );
          },
        ),
        const Divider(),
        open(AppIcons.premium, l10n.premiumTitle, AppRoutes.premium),
        const Divider(),
        open(AppIcons.download, l10n.dataTitle, AppRoutes.exportData),
        const Divider(),
        open(AppIcons.privacy, l10n.privacyTitle, AppRoutes.privacy),
        const Divider(),
        open(AppIcons.help, l10n.helpTitle, AppRoutes.help),
        const Divider(),
        open(AppIcons.about, l10n.aboutTitle, AppRoutes.about),
        if (!kReleaseMode) ...[
          const Divider(),
          open(AppIcons.gallery, l10n.openGallery, AppRoutes.gallery),
        ],
        const Divider(),
        AppListRow(
          icon: AppIcons.logOut,
          label: l10n.logOutAction,
          danger: true,
          onTap: ref.read(authControllerProvider.notifier).logOut,
        ),
        const Divider(),
        AppListRow(
          icon: AppIcons.delete,
          label: l10n.deleteTitle,
          danger: true,
          onTap: () => context.push(AppRoutes.deleteAccount),
        ),
      ],
    );
  }
}
