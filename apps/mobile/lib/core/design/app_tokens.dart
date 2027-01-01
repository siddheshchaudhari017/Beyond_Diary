import 'package:flutter/widgets.dart';

/// Gaps. Use small steps inside a group and [xl] or [xxl] between sections.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double page = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class AppRadii {
  static const Radius _small = Radius.circular(8);
  static const Radius _medium = Radius.circular(12);
  static const Radius _large = Radius.circular(16);

  static const BorderRadius small = BorderRadius.all(_small);
  static const BorderRadius medium = BorderRadius.all(_medium);
  static const BorderRadius large = BorderRadius.all(_large);
  static const BorderRadius card = BorderRadius.all(Radius.circular(22));
  static const BorderRadius frame = BorderRadius.all(Radius.circular(32));
  static const BorderRadius sheet = BorderRadius.vertical(
    top: Radius.circular(24),
  );
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}

abstract final class AppSizes {
  /// Smallest comfortable touch area on Android; also covers iOS (44).
  static const double touchTarget = 48;
  static const double button = 52;
  static const double icon = 24;
  static const double iconSmall = 20;

  /// Keeps lines readable on tablets.
  static const double maxContentWidth = 560;
}

abstract final class AppMotion {
  static const Duration _quick = Duration(milliseconds: 150);

  /// Turned off in tests, which wait until nothing moves any more.
  @visibleForTesting
  static bool endless = true;

  /// Whether movement that never ends may run, such as fire or breathing.
  static bool alive(BuildContext context) =>
      endless && !MediaQuery.disableAnimationsOf(context);

  /// Zero when the user has asked the phone to reduce motion.
  static Duration quick(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : _quick;
}

/// Image shapes by role. Images are cropped to these, never stretched.
abstract final class AppRatios {
  static const double cover = 16 / 9;
  static const double thumbnail = 4 / 3;
}
