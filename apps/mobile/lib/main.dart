import 'package:beyond_diary/app/app.dart';
import 'package:beyond_diary/core/config/public_config.dart';
import 'package:beyond_diary/core/design/theme_controller.dart';
import 'package:beyond_diary/core/storage/token_store.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Figtree', 'StorybookDisplay']) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$font-OFL.txt'));
    }
  });
  final config = PublicConfig.fromEnvironment();
  final preferences = await SharedPreferences.getInstance();
  final tokens = await TokenStore.load(
    const FlutterSecureStorage(),
    preferences,
  );
  runApp(
    ProviderScope(
      // Screens show an error with a retry button instead of retrying silently.
      retry: (_, _) => null,
      overrides: [
        publicConfigProvider.overrideWithValue(config),
        sharedPreferencesProvider.overrideWithValue(preferences),
        tokenStoreProvider.overrideWithValue(tokens),
      ],
      child: const BeyondDiaryApp(),
    ),
  );
}
