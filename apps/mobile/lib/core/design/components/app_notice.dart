import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A problem that concerns the whole form. Read aloud when it appears.
class AppErrorNotice extends StatelessWidget {
  const AppErrorNotice(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.errorSurface,
          borderRadius: AppRadii.medium,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(AppIcons.error, color: c.error),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  message,
                  style: context.text.labelMedium?.copyWith(color: c.error),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A short confirmation after something has really finished.
void showAppMessage(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
