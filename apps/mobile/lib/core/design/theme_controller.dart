import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loaded in `main`, so the first frame already has the right theme.
/// For ordinary settings only. Tokens belong in secure storage.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('sharedPreferencesProvider was not overridden'),
);

final themeControllerProvider =
    NotifierProvider<ThemeController, AppThemeChoice>(ThemeController.new);

class ThemeController extends Notifier<AppThemeChoice> {
  static const storageKey = 'theme';

  @override
  AppThemeChoice build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(storageKey);
    return AppThemeChoice.values.asNameMap()[saved] ?? AppThemeChoice.cartoon;
  }

  Future<void> select(AppThemeChoice choice) async {
    state = choice;
    await ref
        .read(sharedPreferencesProvider)
        .setString(storageKey, choice.name);
  }
}
