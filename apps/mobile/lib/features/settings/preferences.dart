import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/core/design/theme_controller.dart';
import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum ReminderSound {
  chime,
  standard,
  silent;

  /// `default` is a reserved word in Dart.
  String get code => this == standard ? 'default' : name;
}

class Preferences {
  const Preferences({
    required this.theme,
    required this.reminderTime,
    required this.reminderSound,
    required this.emailReminders,
    required this.pushReminders,
    this.language = 'en',
  });

  /// Offered when a reminder is switched on.
  static const suggestedTime = TimeOfDay(hour: 20, minute: 30);

  Preferences.fromJson(Map<String, dynamic> json)
    : theme =
          AppThemeChoice.values.asNameMap()[json['theme']] ??
          AppThemeChoice.cartoon,
      reminderTime = _time(json['reminderTime'] as String?),
      reminderSound = ReminderSound.values.firstWhere(
        (sound) => sound.code == json['reminderSound'],
        orElse: () => ReminderSound.chime,
      ),
      emailReminders = json['emailReminders'] as bool,
      pushReminders = json['pushReminders'] as bool,
      language = json['language'] as String? ?? 'en';

  final AppThemeChoice theme;

  /// Null when the daily reminder is off.
  final TimeOfDay? reminderTime;
  final ReminderSound reminderSound;
  final bool emailReminders;
  final bool pushReminders;

  /// The language of the book.
  final String language;

  static TimeOfDay? _time(String? text) => text == null
      ? null
      : TimeOfDay(
          hour: int.parse(text.substring(0, 2)),
          minute: int.parse(text.substring(3, 5)),
        );

  static String timeCode(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';
}

/// The signed-in user's choices. The server's copy is the truth, so a choice
/// shows only after it is saved and follows the user to a new phone.
final preferencesProvider =
    AsyncNotifierProvider.autoDispose<PreferencesController, Preferences>(
      PreferencesController.new,
    );

class PreferencesController extends AsyncNotifier<Preferences> {
  static const _path = 'me/preferences';

  @override
  Future<Preferences> build() async {
    ref.watch(authControllerProvider);
    return _accept(await ref.watch(apiClientProvider).get(_path));
  }

  /// Sends only what changed. Throws `ApiException` when it was not saved.
  Future<void> change(Map<String, Object?> changes) async {
    final api = ref.read(apiClientProvider);
    final saved = await api.patch(_path, changes);
    if (ref.mounted) state = AsyncData(await _accept(saved));
  }

  Future<Preferences> _accept(Map<String, dynamic> json) async {
    final preferences = Preferences.fromJson(json);
    // Kept on the phone too, so the next start opens in the right colours.
    if (ref.mounted && ref.read(themeControllerProvider) != preferences.theme) {
      await ref
          .read(themeControllerProvider.notifier)
          .select(preferences.theme);
    }
    return preferences;
  }
}
