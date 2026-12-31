import 'package:material_ui/material_ui.dart';

/// Colours named by purpose. Widgets use these and never raw values.
///
/// Values come from the two approved boards, darkened where needed so text
/// reaches 4.5:1 contrast and control outlines reach 3:1.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.controlBorder,
    required this.brand,
    required this.brandEnd,
    required this.onBrand,
    required this.brandText,
    required this.focus,
    required this.success,
    required this.successSurface,
    required this.warning,
    required this.warningSurface,
    required this.error,
    required this.errorSurface,
    required this.streak,
    required this.streakSurface,
    required this.levelSurface,
    required this.rail,
    required this.onRail,
    required this.highlight,
  });

  /// Board 1: cream and purple.
  static const cartoon = AppColors(
    background: Color(0xFFFDF9F0),
    surface: Color(0xFFFFFDF8),
    surfaceMuted: Color(0xFFF4EEE3),
    textPrimary: Color(0xFF1C1A2E),
    textSecondary: Color(0xFF5D596B),
    border: Color(0xFFE8E1D4),
    controlBorder: Color(0xFF8A8495),
    brand: Color(0xFF7253CF),
    brandEnd: Color(0xFF5F49C0),
    onBrand: Color(0xFFFFFFFF),
    brandText: Color(0xFF5B3DB8),
    focus: Color(0xFF5B3DB8),
    success: Color(0xFF1B7138),
    successSurface: Color(0xFFE4FAEA),
    warning: Color(0xFF855600),
    warningSurface: Color(0xFFFDF3D6),
    error: Color(0xFFB3261E),
    errorSurface: Color(0xFFFDE9E7),
    streak: Color(0xFFB0301A),
    streakSurface: Color(0xFFFDF3D6),
    levelSurface: Color(0xFFE6E5F7),
    rail: Color(0xFF2A7D3E),
    onRail: Color(0xFFFFFFFF),
    highlight: Color(0xFFB86E00),
  );

  /// Board 2's navy, used for every screen.
  static const dark = AppColors(
    background: Color(0xFF04162F),
    surface: Color(0xFF0B2244),
    surfaceMuted: Color(0xFF12305A),
    textPrimary: Color(0xFFF4F7FF),
    textSecondary: Color(0xFFB4C2DC),
    border: Color(0xFF1F3A63),
    controlBorder: Color(0xFF6F89B5),
    brand: Color(0xFF3F55C6),
    brandEnd: Color(0xFF2F46AE),
    onBrand: Color(0xFFFFFFFF),
    brandText: Color(0xFFA6B8FF),
    focus: Color(0xFFA6B8FF),
    success: Color(0xFF7FE0A0),
    successSurface: Color(0xFF0C3A35),
    warning: Color(0xFFFCC96B),
    warningSurface: Color(0xFF3A2E17),
    error: Color(0xFFFFB4AB),
    errorSurface: Color(0xFF4A1C24),
    streak: Color(0xFFFFB36B),
    streakSurface: Color(0xFF0A2A57),
    levelSurface: Color(0xFF17305F),
    rail: Color(0xFF1762B8),
    onRail: Color(0xFFFFFFFF),
    highlight: Color(0xFFFCB950),
  );

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;

  /// Quiet separation between groups. Not enough alone to mark a control.
  final Color border;

  /// Outline of fields and other controls.
  final Color controlBorder;
  final Color brand;
  final Color brandEnd;
  final Color onBrand;

  /// Brand colour for text and icons placed on ordinary surfaces.
  final Color brandText;
  final Color focus;
  final Color success;
  final Color successSurface;
  final Color warning;
  final Color warningSurface;
  final Color error;
  final Color errorSurface;
  final Color streak;
  final Color streakSurface;
  final Color levelSurface;

  /// Journal date markers.
  final Color rail;
  final Color onRail;

  /// Stars and rewards.
  final Color highlight;

  LinearGradient get brandGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [brand, brandEnd],
  );

  /// Lifts the main action off the page.
  List<BoxShadow> get brandShadow => [
    BoxShadow(
      color: brandEnd.withValues(alpha: 0.28),
      blurRadius: 14,
      offset: const Offset(0, 5),
    ),
  ];

  @override
  AppColors copyWith() => this;

  /// Themes switch at once; there is no in-between palette to define.
  @override
  AppColors lerp(AppColors? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// Fixed by Google for its logo, in both themes.
abstract final class GoogleColors {
  static const blue = Color(0xFF4285F4);
  static const green = Color(0xFF34A853);
  static const yellow = Color(0xFFFBBC05);
  static const red = Color(0xFFEA4335);
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
