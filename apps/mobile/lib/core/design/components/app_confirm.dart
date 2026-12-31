import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Asks before something that cannot be undone.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final c = context.colors;
  final sure = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.large),
      title: Text(title, style: context.text.titleLarge),
      content: Text(body, style: context.text.bodyLarge),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            AppLocalizations.of(context).actionCancel,
            style: context.text.labelLarge,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            action,
            style: context.text.labelLarge?.copyWith(color: c.error),
          ),
        ),
      ],
    ),
  );
  return sure ?? false;
}
