import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The four moods in the board's calendar legend, best first.
enum Mood {
  great(AppIcons.moodGreat),
  good(AppIcons.moodGood),
  okay(AppIcons.moodOkay),
  notGood(AppIcons.moodNotGood);

  const Mood(this.icon);

  final IconData icon;

  String label(AppLocalizations l10n) => switch (this) {
    great => l10n.moodGreat,
    good => l10n.moodGood,
    okay => l10n.moodOkay,
    notGood => l10n.moodNotGood,
  };

  Color color(AppColors c) => switch (this) {
    great => c.success,
    good => c.brandText,
    okay => c.highlight,
    notGood => c.error,
  };
}

/// A face, so a mood never depends on colour alone.
class MoodIcon extends StatelessWidget {
  const MoodIcon(this.mood, {this.size = AppSizes.icon, super.key});

  final Mood mood;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    mood.icon,
    size: size,
    color: mood.color(context.colors),
    semanticLabel: mood.label(AppLocalizations.of(context)),
  );
}
