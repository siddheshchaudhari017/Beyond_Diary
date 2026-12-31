import 'dart:io';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  for (final theme in AppThemeChoice.values) {
    group(theme.name, () {
      final AppColors c = theme.colors;
      final surfaces = {
        'background': c.background,
        'surface': c.surface,
        'surfaceMuted': c.surfaceMuted,
        'streakSurface': c.streakSurface,
        'levelSurface': c.levelSurface,
        'successSurface': c.successSurface,
        'warningSurface': c.warningSurface,
        'errorSurface': c.errorSurface,
      };

      void check(String name, Color front, Color back, double minimum) => test(
        '$name reaches $minimum:1',
        () => expect(contrast(front, back), greaterThanOrEqualTo(minimum)),
      );

      surfaces.forEach((name, color) {
        check('primary text on $name', c.textPrimary, color, 4.5);
        check('secondary text on $name', c.textSecondary, color, 4.5);
      });
      for (final name in ['background', 'surface']) {
        check('brand text on $name', c.brandText, surfaces[name]!, 4.5);
        check('error text on $name', c.error, surfaces[name]!, 4.5);
        check('control outline on $name', c.controlBorder, surfaces[name]!, 3);
        check('focus outline on $name', c.focus, surfaces[name]!, 3);
        check('reward icon on $name', c.highlight, surfaces[name]!, 3);
        check('success mark on $name', c.success, surfaces[name]!, 3);
      }
      check('reward icon on its card', c.highlight, c.warningSurface, 3);
      check('button text, top', c.onBrand, c.brand, 4.5);
      check('button text, bottom', c.onBrand, c.brandEnd, 4.5);
      check('streak text', c.streak, c.streakSurface, 4.5);
      check('success text', c.success, c.successSurface, 4.5);
      check('warning text', c.warning, c.warningSurface, 4.5);
      check('error text on its card', c.error, c.errorSurface, 4.5);
      check('date marker text', c.onRail, c.rail, 4.5);
      check('progress on its track', c.brandText, c.surfaceMuted, 3);
    });
  }

  test('only the palette file contains raw colours', () {
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => !file.path.endsWith('app_colors.dart'))
        .where(
          (file) =>
              RegExp(r'Color\(0x|Color\.from|\bColors\.')
                  .hasMatch(file.readAsStringSync()),
        )
        .map((file) => file.path);
    expect(offenders, isEmpty);
  });
}
