import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_picker.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the current choice and opens a list to change it.
class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.placeholder = '',
    super.key,
  });

  /// Title of the list, also read aloud.
  final String label;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  /// Shown while nothing is chosen.
  final String placeholder;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(AppSpacing.md),
    onTap: () async {
      final choice = await showAppPicker(
        context,
        title: label,
        options: options,
        selected: selected,
      );
      if (choice != null) onSelected(choice);
    },
    child: Row(
      children: [
        Expanded(
          child: Text(
            options[selected] ?? placeholder,
            semanticsLabel: '$label: ${options[selected] ?? placeholder}',
            style: context.text.titleSmall,
          ),
        ),
        Icon(AppIcons.expand, color: context.colors.textSecondary),
      ],
    ),
  );
}
