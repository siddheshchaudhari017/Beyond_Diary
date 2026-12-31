import 'package:material_ui/material_ui.dart';

/// The app's only icon family: Material Icons, rounded or outlined.
/// It ships with Flutter, so no extra package is needed. Filled versions mark
/// a selected or completed state.
abstract final class AppIcons {
  static const home = Icons.home_outlined;
  static const homeSelected = Icons.home_rounded;
  static const journal = Icons.article_outlined;
  static const journalSelected = Icons.article_rounded;
  static const book = Icons.menu_book_outlined;
  static const bookSelected = Icons.menu_book_rounded;
  static const profile = Icons.account_circle_outlined;
  static const profileSelected = Icons.account_circle_rounded;
  static const add = Icons.add_rounded;

  static const search = Icons.search_rounded;
  static const notifications = Icons.notifications_none_rounded;
  static const forward = Icons.chevron_right_rounded;
  static const star = Icons.star_outline_rounded;
  static const starSelected = Icons.star_rounded;
  static const show = Icons.visibility_outlined;
  static const hide = Icons.visibility_off_outlined;

  static const person = Icons.person_outline_rounded;
  static const email = Icons.mail_outline_rounded;
  static const password = Icons.lock_outline_rounded;

  static const done = Icons.check_circle_rounded;
  static const locked = Icons.lock_outline_rounded;
  static const error = Icons.error_outline_rounded;
  static const streak = Icons.local_fire_department_rounded;
  static const achievement = Icons.emoji_events_outlined;
  static const reminder = Icons.schedule_rounded;
  static const language = Icons.language_rounded;
  static const theme = Icons.palette_outlined;
  static const logOut = Icons.logout_rounded;
  static const apple = Icons.apple;
  static const code = Icons.pin_outlined;
}
