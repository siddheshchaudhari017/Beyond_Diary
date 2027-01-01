import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/motion.dart';
import 'package:beyond_diary/core/design/error_text.dart';
import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/features/settings/preferences.dart';
import 'package:beyond_diary/features/settings/settings_page.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "Step 1 of 2".
class SetupSteps extends StatelessWidget {
  const SetupSteps(this.step, {super.key});

  static const _count = 2;

  final int step;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).setupStep(step, _count),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= _count; i++)
          Container(
            width: i == step ? 28 : 10,
            height: 10,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: i <= step
                  ? context.colors.brandText
                  : context.colors.controlBorder,
              borderRadius: AppRadii.pill,
            ),
          ),
      ],
    ),
  );
}

/// Step 2. Every choice already has a value, so the page can be skipped.
class SetupPreferencesPage extends ConsumerWidget {
  const SetupPreferencesPage({super.key});

  Future<void> _finish(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(apiClientProvider).patch('me', {'setupDone': true});
      // Home would send the user back here with the old answer.
      ref.invalidate(profileProvider);
      await ref.read(profileProvider.future);
    } on ApiException catch (error) {
      if (context.mounted) {
        showAppMessage(context, errorText(AppLocalizations.of(context), error));
      }
      return;
    }
    if (context.mounted) context.go(AppRoutes.setupReady);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final avatar = ref.watch(profileProvider).value?.avatar;
    void save(Map<String, Object?> changes) =>
        saveChoice(context, ref, changes);
    Widget group(IconData icon, String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: c.brandText),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(title, style: context.text.titleMedium)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ...children,
          ],
        ),
      ),
    );
    Widget toggle(String label, bool value, ValueChanged<bool> onChanged) =>
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: context.text.bodyLarge),
          value: value,
          onChanged: onChanged,
        );

    return AppPage(
      action: AppButton(
        label: l10n.actionContinue,
        onPressed: () => _finish(context, ref),
      ),
      children: [
        Row(
          children: [
            AppButton(
              label: l10n.actionSkip,
              style: AppButtonStyle.text,
              onPressed: () => _finish(context, ref),
            ),
            const Spacer(),
            const SetupSteps(2),
          ],
        ),
        Row(
          children: [
            SizedBox(
              width: 104,
              child: AvatarView(
                avatar ?? Avatar.standard,
                action: AvatarAction.wave,
                part: const Rect.fromLTWH(10, 0, 190, 220),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.setupTitle,
                      style: context.text.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.setupBody,
                    style: context.text.bodyLarge?.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        PreferencesView(
          builder: (saved) {
            final time = saved.reminderTime;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                group(AppIcons.reminder, l10n.reminderTitle, [
                  toggle(
                    l10n.reminderDaily,
                    time != null,
                    (on) => save({
                      'reminderTime': on
                          ? Preferences.timeCode(Preferences.suggestedTime)
                          : null,
                    }),
                  ),
                  if (time != null) ...[
                    Semantics(
                      button: true,
                      label: '${l10n.reminderTime}: ${time.format(context)}',
                      excludeSemantics: true,
                      child: Material(
                        color: c.levelSurface,
                        borderRadius: AppRadii.large,
                        child: InkWell(
                          borderRadius: AppRadii.large,
                          onTap: () async {
                            final chosen = await showTimePicker(
                              context: context,
                              initialTime: time,
                            );
                            if (chosen != null && chosen != time) {
                              save({
                                'reminderTime': Preferences.timeCode(chosen),
                              });
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                time.format(context),
                                style: context.text.headlineMedium?.copyWith(
                                  color: c.brandText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    toggle(
                      l10n.setupReminderEmail,
                      saved.emailReminders,
                      (on) => save({'emailReminders': on}),
                    ),
                    Text(
                      l10n.reminderNotSentYet,
                      style: context.text.bodyMedium?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ]),
                if (time != null)
                  group(AppIcons.sound, l10n.soundTitle, [
                    AppChoiceChips(
                      options: soundNames(l10n),
                      selected: saved.reminderSound,
                      onSelected: (sound) =>
                          save({'reminderSound': sound.code}),
                    ),
                  ]),
                group(AppIcons.language, l10n.languageTitle, [
                  AppChoiceChips(
                    options: languageNames(l10n),
                    selected: saved.language,
                    onSelected: (code) => save({'language': code}),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.languageNote,
                    style: context.text.bodyMedium?.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ]),
                group(AppIcons.theme, l10n.themeLabel, [
                  AppChoiceChips(
                    options: {
                      for (final theme in AppThemeChoice.values)
                        theme: themeName(l10n, theme),
                    },
                    selected: saved.theme,
                    onSelected: (theme) => save({'theme': theme.name}),
                  ),
                ]),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The end of the setup leads to the first entry.
class SetupReadyPage extends ConsumerWidget {
  const SetupReadyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider).value;
    final name = profile?.name.trim().split(RegExp(r'\s+')).first ?? '';
    final height = (MediaQuery.sizeOf(context).height * 0.46).clamp(
      220.0,
      440.0,
    );
    return AppPage(
      action: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: l10n.readyWrite,
            icon: AppIcons.edit,
            onPressed: () {
              context
                ..go(AppRoutes.home)
                ..push(AppRoutes.capture);
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            child: AppButton(
              label: l10n.readyLater,
              style: AppButtonStyle.text,
              onPressed: () {
                context.go(AppRoutes.home);
                return null;
              },
            ),
          ),
        ],
      ),
      children: [
        SizedBox(
          height: height + AppSpacing.xxl,
          child: Stack(
            children: [
              Positioned.fill(
                top: AppSpacing.xxl,
                child: Center(
                  child: AvatarView(
                    profile?.avatar ?? Avatar.standard,
                    action: AvatarAction.cheer,
                  ),
                ),
              ),
              const Positioned.fill(child: Confetti()),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          header: true,
          child: Text(
            l10n.readyTitle(name),
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.readyBody,
          textAlign: TextAlign.center,
          style: context.text.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
