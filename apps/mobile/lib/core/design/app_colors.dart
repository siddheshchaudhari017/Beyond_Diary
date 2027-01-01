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

/// The road of the Journey tab. It has a day and a night.
class PebbleColors {
  const PebbleColors._(this.page, this.pale, this.strong, this.shadow);

  final Color page;

  /// Each pebble goes from pale to strong.
  final Color pale;
  final Color strong;
  final Color shadow;

  static const _cartoon = PebbleColors._(
    Color(0xFFFDFAFE),
    Color(0xFFF3EAFD),
    Color(0xFFE2D6FC),
    Color(0xFF7B5FC4),
  );
  static const _light = PebbleColors._(
    Color(0xFFFBFCFF),
    Color(0xFFEAF0FE),
    Color(0xFFD5E0FC),
    Color(0xFF4B62B5),
  );
  static const _dark = PebbleColors._(
    Color(0xFF020F2A),
    Color(0xFF0C2146),
    Color(0xFF1D3A70),
    Color(0xFF00040F),
  );

  static PebbleColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? _dark
      : context.colors == AppColors.cartoon
      ? _cartoon
      : _light;
}

class JourneyColors {
  const JourneyColors._({
    required this.skyLow,
    required this.hillFar,
    required this.hillNear,
    required this.ground,
    required this.groundLow,
    required this.road,
    required this.roadLow,
    required this.curb,
    required this.curbShade,
    required this.lane,
    required this.cloud,
    required this.leaf,
    required this.leafLight,
    required this.trunk,
    required this.rock,
    required this.night,
  });

  static const _day = JourneyColors._(
    skyLow: Color(0xFFDDE8FF),
    hillFar: Color(0xFFCFE3D0),
    hillNear: Color(0xFFBBDCAE),
    ground: Color(0xFFD6EBC2),
    groundLow: Color(0xFFF3F0DC),
    road: Color(0xFF57515F),
    roadLow: Color(0xFF443F4C),
    curb: Color(0xFFF4EFEA),
    curbShade: Color(0xFFBDB4B4),
    lane: Color(0xFFF7F2EA),
    cloud: Color(0xFFFFFFFF),
    leaf: Color(0xFF63A53C),
    leafLight: Color(0xFF8CC658),
    trunk: Color(0xFF8A5A36),
    rock: Color(0xFFA7A3AE),
    night: false,
  );
  static const _night = JourneyColors._(
    skyLow: Color(0xFF2B4A86),
    hillFar: Color(0xFF1E3B68),
    hillNear: Color(0xFF1B4557),
    ground: Color(0xFF1C4A50),
    groundLow: Color(0xFF12333F),
    road: Color(0xFF4A4E66),
    roadLow: Color(0xFF35394E),
    curb: Color(0xFFA9B4CC),
    curbShade: Color(0xFF6B7690),
    lane: Color(0xFFE6EAF6),
    cloud: Color(0xFF6F8CC4),
    leaf: Color(0xFF2F7550),
    leafLight: Color(0xFF479766),
    trunk: Color(0xFF6A4A36),
    rock: Color(0xFF6E7790),
    night: true,
  );

  static JourneyColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _night : _day;

  final Color skyLow;
  final Color hillFar;
  final Color hillNear;
  final Color ground;
  final Color groundLow;
  final Color road;
  final Color roadLow;
  final Color curb;
  final Color curbShade;
  final Color lane;
  final Color cloud;
  final Color leaf;
  final Color leafLight;
  final Color trunk;
  final Color rock;
  final bool night;

  /// Road signs look the same by day and by night.
  static const sign = Color(0xFFFFCB2E);
  static const signLow = Color(0xFFF9B115);
  static const signInk = Color(0xFF3A2606);
  static const start = Color(0xFF2F8A4A);
  static const startLow = Color(0xFF1F6E38);
  static const startInk = Color(0xFFFFFFFF);
  static const blank = Color(0xFFE9E4D8);
  static const blankLow = Color(0xFFD9D2C2);
  static const blankInk = Color(0xFF5F5A4E);
  static const post = Color(0xFF6D7080);
  static const postLight = Color(0xFF9A9DAC);
  static const glow = Color(0xFFFFD84A);
  static const shadow = Color(0xFF1C1A2E);
}

/// The flowers beside the road.
abstract final class FlowerColors {
  static const rose = Color(0xFFE94F6F);
  static const white = Color(0xFFFFFFFF);
  static const heart = Color(0xFFFFB81F);
}

/// The target of today's goal.
abstract final class TargetColors {
  static const ring = Color(0xFFE5484D);
  static const gap = Color(0xFFFFFFFF);
  static const arrow = Color(0xFF5B3DB8);
}

/// The living flame of the streak page, from the outside in.
abstract final class FireColors {
  static const outer = Color(0xFFF2552C);
  static const middle = Color(0xFFFF8A2A);
  static const inner = Color(0xFFFFC53D);
  static const core = Color(0xFFFFF3B8);
  static const glow = Color(0xFFFF9A3D);
}

/// Everything that belongs to Premium.
abstract final class PremiumColors {
  static const start = Color(0xFFFFE29A);
  static const end = Color(0xFFF6AE3A);
  static const ink = Color(0xFF3A2606);
  static const badge = Color(0xFF3A2606);
  static const onBadge = Color(0xFFFFE29A);
  static const shine = Color(0xFFFFFFFF);
}

/// What a character can be coloured with. The codes come from the server.
abstract final class AvatarColors {
  static const flush = Color(0xFFE2563C);
  static const water = Color(0xFF6BB8F2);
  static const heart = Color(0xFFE94F6F);
  static const spark = Color(0xFFFFB81F);
  static const steam = Color(0xFFB9B4C4);
  static const paper = Color(0xFFFDF3DC);
  static const binding = Color(0xFFA9382F);

  /// What shadows on and around the character turn to.
  static const shade = Color(0xFF3A1D4D);

  /// A shadow on a colour is a deeper tone of it and never grey.
  static Color shaded(Color color, double by) {
    final deep = Color.from(
      alpha: 1,
      red: color.r * color.r,
      green: color.g * color.g,
      blue: color.b * color.b,
    );
    return Color.lerp(
      color,
      Color.lerp(deep, shade, 0.22)!.withValues(alpha: color.a),
      by,
    )!;
  }

  static const skin = {
    'porcelain': Color(0xFFFBE0D0),
    'fair': Color(0xFFF8D0B4),
    'peach': Color(0xFFF2BC94),
    'honey': Color(0xFFE5A878),
    'tan': Color(0xFFD2915F),
    'caramel': Color(0xFFB57646),
    'brown': Color(0xFF8B5431),
    'deep': Color(0xFF5E3822),
  };
  static const hair = {
    'black': Color(0xFF2A262C),
    'espresso': Color(0xFF3F2A22),
    'brown': Color(0xFF6B4229),
    'auburn': Color(0xFF8C3F26),
    'ginger': Color(0xFFC9682C),
    'blonde': Color(0xFFE6BF6E),
    'silver': Color(0xFFB9BDC9),
    'rose': Color(0xFFEE8FB4),
    'ocean': Color(0xFF3F8FD6),
    'violet': Color(0xFF8658CF),
  };
  static const eyes = {
    'black': Color(0xFF2A211E),
    'brown': Color(0xFF6A3F22),
    'hazel': Color(0xFF94713A),
    'green': Color(0xFF4C8B57),
    'blue': Color(0xFF3F7FC4),
    'grey': Color(0xFF7A8796),
  };
  static const cloth = {
    'black': Color(0xFF2E2D36),
    'white': Color(0xFFF7F5F2),
    'grey': Color(0xFF9A9DA8),
    'navy': Color(0xFF2B3A6B),
    'blue': Color(0xFF3F74CC),
    'sky': Color(0xFF86C3EE),
    'teal': Color(0xFF2FA39A),
    'green': Color(0xFF4C9A57),
    'yellow': Color(0xFFF6C63C),
    'orange': Color(0xFFF0883A),
    'red': Color(0xFFD8413F),
    'pink': Color(0xFFF08FB2),
    'purple': Color(0xFF7C57C8),
    'brown': Color(0xFF7C543A),
    'cream': Color(0xFFEFDFC4),
  };
  static const ink = Color(0xFF241A1C);
  static const light = Color(0xFFFFFFFF);
  static const cheek = Color(0xFFF0736A);
  static const mouth = Color(0xFF7D2430);
  static const tongue = Color(0xFFF0808A);
  static const lip = Color(0xFFC4525A);
  static const gold = Color(0xFFF5C445);
  static const ruby = Color(0xFFD83A56);
  static const lens = Color(0xFF26283A);

  /// The little stage behind the character.
  static const stageTop = Color(0xFFD9E1FB);
  static const stageLow = Color(0xFFFFFFFF);
  static const stageFloor = Color(0xFFC6CFF0);
  static const stageNightTop = Color(0xFF2A3566);
  static const stageNightLow = Color(0xFF17204A);
  static const stageNightFloor = Color(0xFF10183A);
}

/// The mentor robot, in the colours of its picture on the board.
abstract final class RobotColors {
  static const shell = Color(0xFFF3E9F8);
  static const shellShade = Color(0xFFC9B7DF);
  static const outline = Color(0xFF7E6CA3);
  static const visor = Color(0xFF0E1440);
  static const visorLight = Color(0xFF26317A);
  static const eye = Color(0xFF5FF0E0);
  static const eyeLow = Color(0xFF25B9B6);
  static const love = Color(0xFFFF7BA5);
  static const joint = Color(0xFF3E6BD6);
  static const jointShade = Color(0xFF27479E);
  static const lamp = Color(0xFFFFD45C);
  static const shadow = Color(0xFF2A2150);
}

/// The printed book on the Premium page. The same as in the PDF.
abstract final class BookColors {
  static const foil = Color(0xFFFFDF8A);
  static const gold = Color(0xFFF2C94C);
  static const deepGold = Color(0xFFD99B2B);
  static const onCover = Color(0xFFFFFFFF);
  static const board = Color(0xFF1C1F63);
  static const spine = Color(0xFF0B1037);
  static const paper = Color(0xFFFFF9EA);
  static const paperEdge = Color(0xFFE3D3B0);
  static const print = Color(0xFFCFC0E6);
  static const shade = Color(0xFF241503);
  static const dust = Color(0xFFFFF6D0);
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
