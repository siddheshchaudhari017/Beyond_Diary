import 'package:beyond_diary/app/app.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/core/design/theme_controller.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void setScreen(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

/// Starts the whole app with whatever preferences are currently saved.
Future<void> pumpApp(WidgetTester tester) async {
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: const BeyondDiaryApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Shows one widget in [theme].
Future<void> pumpThemed(
  WidgetTester tester,
  Widget child, {
  AppThemeChoice theme = AppThemeChoice.cartoon,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  bool reduceMotion = false,
  bool fullPage = false,
}) async {
  SharedPreferences.setMockInitialValues({'theme': theme.name});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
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
