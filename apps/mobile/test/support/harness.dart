import 'package:beyond_diary/app/app.dart';
import 'package:beyond_diary/core/config/public_config.dart';
import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/core/design/theme_controller.dart';
import 'package:beyond_diary/core/device/device_files.dart';
import 'package:beyond_diary/core/device/speaker.dart';
import 'package:beyond_diary/core/device/voice_recorder.dart';
import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/core/storage/token_store.dart';
import 'package:beyond_diary/features/auth/data/auth_repository.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_drawing.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/onboarding/onboarding_page.dart';
import 'package:beyond_diary/features/premium/story_book.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// Pictures load outside the test clock, so load them before looking.
Future<void> loadArt(WidgetTester tester) => tester.runAsync(() async {
  final context = tester.element(find.byType(Navigator).first);
  await Future.wait([
    for (final art in AppArt.values) precacheImage(art.image, context),
    precacheImage(BookCover.art, context),
  ]);
});

void setScreen(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

/// Starts the whole app with whatever preferences are currently saved.
///
/// Someone is signed in unless [signedIn] is false. Null keeps the session
/// left by the previous start. Onboarding shows only on the [firstStart].
Future<void> pumpApp(
  WidgetTester tester, {
  FakeApi? api,
  FakeDevice? device,
  bool? signedIn = true,
  bool firstStart = false,
  bool website = false,
}) async {
  // A tap that hits nothing is a mistake in the test or the layout.
  WidgetController.hitTestWarningShouldBeFatal = true;
  final preferences = await SharedPreferences.getInstance();
  await preferences.setBool('installed', true);
  if (!firstStart) await preferences.setBool('onboarded', true);
  if (signedIn != null) {
    FlutterSecureStorage.setMockInitialValues({
      if (signedIn) 'session': '{"access":"access-0","refresh":"refresh-0"}',
    });
  }
  final phone = device ?? FakeDevice();
  final tokens = await TokenStore.load(
    const FlutterSecureStorage(),
    preferences,
  );
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        publicConfigProvider.overrideWithValue(
          PublicConfig.parse(apiBaseUrl: 'http://api.test', isRelease: false),
        ),
        onboardEveryVisitProvider.overrideWithValue(website),
        tokenStoreProvider.overrideWithValue(tokens),
        voiceRecorderProvider.overrideWithValue(() => phone.newRecorder()),
        deviceFilesProvider.overrideWithValue(phone),
        speakerProvider.overrideWithValue(phone.speaker),
        // Real pictures are made outside the test clock.
        characterDrawingProvider.overrideWithValue((_) async => onePixel),
        httpAdapterProvider.overrideWithValue(api ?? FakeApi()),
        timezoneProvider.overrideWithValue(() async => 'Asia/Kolkata'),
      ],
      child: const BeyondDiaryApp(),
    ),
  );
  await loadArt(tester);
  await tester.pumpAndSettle();
}

/// Shows one widget in [theme].
Future<void> pumpThemed(
  WidgetTester tester,
  Widget child, {
  AppThemeChoice theme = AppThemeChoice.light,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  bool reduceMotion = false,
  bool fullPage = false,
  List<Override> overrides = const [],
}) async {
  SharedPreferences.setMockInitialValues({'theme': theme.name});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        // Nobody is signed in here.
        userAvatarProvider.overrideWithValue(Avatar.standard),
        ...overrides,
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.data,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, page) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: Directionality(textDirection: direction, child: page!),
        ),
        home: fullPage ? child : Scaffold(body: Center(child: child)),
      ),
    ),
  );
  await tester.pump();
}
