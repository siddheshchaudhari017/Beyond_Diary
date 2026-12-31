import 'package:beyond_diary/app/app.dart';
import 'package:beyond_diary/core/config/public_config.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  final config = PublicConfig.fromEnvironment();
  runApp(
    ProviderScope(
      overrides: [publicConfigProvider.overrideWithValue(config)],
      child: const BeyondDiaryApp(),
    ),
  );
}
