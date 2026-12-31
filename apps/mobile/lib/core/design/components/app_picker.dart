import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for one of [options]. Null when closed without choosing.
Future<T?> showAppPicker<T>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  required T? selected,
  Map<T, IconData> icons = const {},
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: context.colors.surface,
  constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
  shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheet),
  builder: (context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.md,
          ),
          child: Semantics(
            header: true,
            child: Text(title, style: context.text.titleLarge),
          ),
        ),
        for (final MapEntry(:key, :value) in options.entries)
          MergeSemantics(
            child: Semantics(
              button: true,
              inMutuallyExclusiveGroup: true,
              selected: key == selected,
              child: InkWell(
                onTap: () => Navigator.pop(context, key),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.page,
                    vertical: AppSpacing.lg,
                  ),
                  child: Row(
                    children: [
                      if (icons[key] case final icon?) ...[
                        Icon(icon, color: context.colors.brandText),
                        const SizedBox(width: AppSpacing.lg),
                      ],
                      Expanded(
                        child: Text(value, style: context.text.titleMedium),
                      ),
                      if (key == selected)
                        Icon(
                          AppIcons.selected,
                          color: context.colors.brandText,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  ),
);
