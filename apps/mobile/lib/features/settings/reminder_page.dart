import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/features/settings/preferences.dart';
import 'package:beyond_diary/features/settings/settings_page.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Not drawn on the boards. The choices are saved now; Sprint 11 sends the
/// reminders, and until then the page says so.
class ReminderPage extends ConsumerWidget {
  const ReminderPage({super.key});

  /// The time shown on the board.
  static const _suggested = TimeOfDay(hour: 19, minute: 30);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    Widget toggle(String label, bool value, ValueChanged<bool>? onChanged) =>
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: context.text.titleMedium),
          value: value,
          onChanged: onChanged,
        );

    return AppPage(
      title: l10n.reminderTitle,
      children: [
        Text(
          l10n.reminderNotSentYet,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PreferencesView(
          builder: (saved) {
            final time = saved.reminderTime;
            void save(Map<String, Object?> changes) =>
                saveChoice(context, ref, changes);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                toggle(
                  l10n.reminderDaily,
                  time != null,
                  (on) => save({
                    'reminderTime': on
                        ? Preferences.timeCode(_suggested)
                        : null,
                  }),
                ),
                if (time != null) ...[
                  const Divider(),
                  AppListRow(
                    icon: AppIcons.reminder,
                    label: l10n.reminderTime,
                    value: time.format(context),
                    onTap: () async {
                      final chosen = await showTimePicker(
                        context: context,
                        initialTime: time,
                      );
                      if (chosen != null && chosen != time) {
                        save({'reminderTime': Preferences.timeCode(chosen)});
                      }
                    },
                  ),
                  const Divider(),
                  toggle(
                    l10n.reminderPush,
                    saved.pushReminders,
                    (on) => save({'pushReminders': on}),
                  ),
                  const Divider(),
                  toggle(
                    l10n.reminderEmail,
                    saved.emailReminders,
                    (on) => save({'emailReminders': on}),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
