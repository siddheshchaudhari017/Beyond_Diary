import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The parts of the design that are night blue even in the Light theme:
/// onboarding, the streak card and page, the book and the mentor.
///
/// [always] is for pictures drawn at night. Otherwise Cartoon keeps its own
/// light colours, as on board 1.
class NightScope extends StatelessWidget {
  const NightScope({required this.child, this.always = false, super.key});

  final Widget child;
  final bool always;

  @override
  Widget build(BuildContext context) => always || context.colors.nightAccents
      ? Theme(data: AppThemeChoice.dark.data, child: child)
      : child;
}
