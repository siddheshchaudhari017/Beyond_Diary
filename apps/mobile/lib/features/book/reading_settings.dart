import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/theme_controller.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The colour of the page. Every pair is readable (contrast above 7).
enum PageColor {
  cream(AppColors.paperCream, AppColors.inkCream, AppColors.accentCream),
  white(AppColors.paperWhite, AppColors.inkWhite, AppColors.accentWhite),
  sepia(AppColors.paperSepia, AppColors.inkSepia, AppColors.accentSepia),
  night(AppColors.paperNight, AppColors.inkNight, AppColors.accentNight);

  const PageColor(this.paper, this.ink, this.accent);

  final Color paper;
  final Color ink;
  final Color accent;

  String label(AppLocalizations l10n) => switch (this) {
    cream => l10n.pageCream,
    white => l10n.pageWhite,
    sepia => l10n.pageSepia,
    night => l10n.pageNight,
  };
}

typedef ReadingSettings = ({int size, PageColor color});

final readingSettingsProvider =
    NotifierProvider<ReadingSettingsController, ReadingSettings>(
      ReadingSettingsController.new,
    );

class ReadingSettingsController extends Notifier<ReadingSettings> {
  /// On top of the text size chosen for the whole phone.
  static const sizes = [15.0, 17.0, 19.0, 22.0, 25.0, 29.0];

  @override
  ReadingSettings build() {
    final saved = ref.watch(sharedPreferencesProvider);
    return (
      size: (saved.getInt('reading-size') ?? 1).clamp(0, sizes.length - 1),
      color:
          PageColor.values.asNameMap()[saved.getString('reading-color')] ??
          PageColor.cream,
    );
  }

  void setSize(int size) {
    state = (size: size.clamp(0, sizes.length - 1), color: state.color);
    ref.read(sharedPreferencesProvider).setInt('reading-size', state.size);
  }

  void setColor(PageColor color) {
    state = (size: state.size, color: color);
    ref.read(sharedPreferencesProvider).setString('reading-color', color.name);
  }
}
