import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/components/phone_frame.dart';
import 'package:beyond_diary/core/design/theme_controller.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class BeyondDiaryApp extends ConsumerWidget {
  const BeyondDiaryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    onGenerateTitle: (context) => AppLocalizations.of(context).appName,
    debugShowCheckedModeBanner: false,
    theme: ref.watch(themeControllerProvider).data,
    themeAnimationDuration: Duration.zero,
    builder: (_, page) => kIsWeb ? PhoneFrame(child: page!) : page!,
    routerConfig: ref.watch(routerProvider),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
  );
}
