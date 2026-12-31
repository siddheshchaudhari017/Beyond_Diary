import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum AppThemeChoice {
  light(AppColors.light, Brightness.light),
  dark(AppColors.dark, Brightness.dark),
  cartoon(AppColors.cartoon, Brightness.light);

  const AppThemeChoice(this.colors, this.brightness);

  final AppColors colors;
  final Brightness brightness;

  ThemeData get data => _buildTheme(colors, brightness);
}

TextStyle _style(double size, FontWeight weight, double height, Color color) =>
    TextStyle(
      fontFamily: 'Figtree',
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      height: height,
      color: color,
    );

ThemeData _buildTheme(AppColors c, Brightness brightness) {
  final text = TextTheme(
    headlineLarge: _style(34, FontWeight.w700, 1.25, c.textPrimary),
    headlineMedium: _style(28, FontWeight.w700, 1.2, c.textPrimary),
    headlineSmall: _style(24, FontWeight.w700, 1.25, c.textPrimary),
    titleLarge: _style(20, FontWeight.w700, 1.3, c.textPrimary),
    titleMedium: _style(16, FontWeight.w600, 1.35, c.textPrimary),
    titleSmall: _style(14, FontWeight.w600, 1.35, c.textPrimary),
    bodyLarge: _style(16, FontWeight.w400, 1.5, c.textPrimary),
    bodyMedium: _style(15, FontWeight.w400, 1.45, c.textPrimary),
    bodySmall: _style(13, FontWeight.w400, 1.4, c.textSecondary),
    labelLarge: _style(16, FontWeight.w600, 1.25, c.textPrimary),
    labelMedium: _style(13, FontWeight.w500, 1.3, c.textPrimary),
    labelSmall: _style(12, FontWeight.w500, 1.3, c.textPrimary),
  );

  OutlineInputBorder field(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: AppRadii.medium,
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    brightness: brightness,
    fontFamily: 'Figtree',
    textTheme: text,
    extensions: [c],
    // iPhones are left out, so they keep their own swipe back.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      },
    ),
    scaffoldBackgroundColor: c.background,
    focusColor: c.focus.withValues(alpha: 0.16),
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: c.brandText,
      onPrimary: c.background,
      secondary: c.brandText,
      onSecondary: c.background,
      error: c.error,
      onError: c.background,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      outline: c.controlBorder,
      outlineVariant: c.border,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.textPrimary,
      titleTextStyle: text.titleLarge,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    dividerTheme: DividerThemeData(color: c.border, space: 1, thickness: 1),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.surface,
      hintStyle: text.bodyLarge?.copyWith(color: c.textSecondary),
      labelStyle: text.bodyLarge?.copyWith(color: c.textSecondary),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith(
        (states) => text.titleSmall!.copyWith(
          color: states.contains(WidgetState.error)
              ? c.error
              : states.contains(WidgetState.focused)
              ? c.brandText
              : c.textSecondary,
        ),
      ),
      errorStyle: text.labelMedium?.copyWith(color: c.error),
      errorMaxLines: 3,
      prefixIconColor: c.textSecondary,
      suffixIconColor: c.textSecondary,
      contentPadding: const EdgeInsets.all(AppSpacing.lg),
      enabledBorder: field(c.controlBorder),
      disabledBorder: field(c.border),
      focusedBorder: field(c.focus, 2),
      errorBorder: field(c.error),
      focusedErrorBorder: field(c.error, 2),
    ),
  );
}
