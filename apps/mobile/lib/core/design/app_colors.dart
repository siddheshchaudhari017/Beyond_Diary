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
    this.nightAccents = true,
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
    nightAccents: false,
  );

  /// Board 2: white and blue, with a few night-blue parts (see `NightScope`).
  static const light = AppColors(
    background: Color(0xFFF8F9FD),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFECEFFA),
    textPrimary: Color(0xFF14182B),
    textSecondary: Color(0xFF565D74),
    border: Color(0xFFE1E6F2),
    controlBorder: Color(0xFF8089A6),
    brand: Color(0xFF3F55C6),
    brandEnd: Color(0xFF2F46AE),
    onBrand: Color(0xFFFFFFFF),
    brandText: Color(0xFF2F46AE),
    focus: Color(0xFF2F46AE),
    success: Color(0xFF1B7138),
    successSurface: Color(0xFFE9F8F0),
    warning: Color(0xFF855600),
    warningSurface: Color(0xFFFFF5DC),
    error: Color(0xFFB3261E),
    errorSurface: Color(0xFFFDEBEA),
    streak: Color(0xFFB0301A),
    streakSurface: Color(0xFFFFF1E3),
    levelSurface: Color(0xFFEDF1FC),
    rail: Color(0xFF1762B8),
    onRail: Color(0xFFFFFFFF),
    highlight: Color(0xFFB86E00),
  );

  /// The navy of board 2's night screens, used for every screen.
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

  /// Streaks, book and mentor use night blue in this theme.
  final bool nightAccents;

  /// Fixed in every theme: the "Read my book" button.
  static const gold = Color(0xFFFBBB4F);
  static const onGold = Color(0xFF231A05);

  /// Paper, print and accent of the pages in the book reader.
  static const paperCream = Color(0xFFFDF8EC);
  static const inkCream = Color(0xFF241F33);
  static const accentCream = Color(0xFF5B3DB8);
  static const paperWhite = Color(0xFFFFFFFF);
  static const inkWhite = Color(0xFF1B1B22);
  static const accentWhite = Color(0xFF3F3A8C);
  static const paperSepia = Color(0xFFF3E4C8);
  static const inkSepia = Color(0xFF3B2A17);
  static const accentSepia = Color(0xFF7A3E12);
  static const paperNight = Color(0xFF17161F);
  static const inkNight = Color(0xFFDDD8E8);
  static const accentNight = Color(0xFFB9A6FF);

  /// Shadows of a bent page.
  static const pageShade = Color(0xFF20160A);
  static const pageLight = Color(0xFFFFFFFF);

  /// Behind onboarding. The last colour matches the edge of the picture.
  LinearGradient get nightSky => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF04122F), Color(0xFF082252), Color(0xFF04122B)],
    stops: [0, 0.5, 0.85],
  );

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

/// The smiling microphone keeps its own colours in every theme.
class MicColors {
  const MicColors();

  final outline = const Color(0xFF3B2A78);
  final metal = const Color(0xFF7A63C7);
  final light = const Color(0xFFE9E2FB);
  final body = const Color(0xFFC3B4EE);
  final shade = const Color(0xFF9C88DA);
  final phones = const Color(0xFF6A4FC0);
  final ink = const Color(0xFF231A45);
  final shine = const Color(0xFFFFFFFF);
  final cheek = const Color(0xFFF2A0B9);
  final mouth = const Color(0xFFB8335A);

  /// The sound waves and the round button.
  static const wave = Color(0xFFD9447A);
  static const button = Color(0xFFD3364A);
  static const buttonRing = Color(0xFFF7C9CF);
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
