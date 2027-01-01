import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A card. Use it only for something the user can open, a featured item, or
/// information that belongs together. Plain content sits on the page.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.color,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.radius = AppRadii.large,
    super.key,
  });

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) => Material(
    color: color ?? context.colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: radius,
      side: BorderSide(color: context.colors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    ),
  );
}

/// A flat settings or menu row.
class AppListRow extends StatelessWidget {
  const AppListRow({
    required this.label,
    required this.onTap,
    this.icon,
    this.value,
    this.danger = false,
    super.key,
  });

  final String label;
  final VoidCallback onTap;

  /// Ends something, such as logging out. Opens nothing, so it has no arrow.
  final bool danger;
  final IconData? icon;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: danger ? c.error : c.textSecondary),
                      const SizedBox(width: AppSpacing.lg),
                    ],
                    // Wraps the value below the label when text is large.
                    Expanded(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.md,
                        children: [
                          Text(
                            label,
                            style: context.text.titleMedium?.copyWith(
                              color: danger ? c.error : null,
                            ),
                          ),
                          if (value != null)
                            Text(
                              value!,
                              style: context.text.bodyMedium?.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (!danger) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Icon(AppIcons.forward, color: c.textSecondary),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A short category label.
class AppTag extends StatelessWidget {
  const AppTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.successSurface,
      borderRadius: AppRadii.small,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Text(
        label,
        style: context.text.labelSmall?.copyWith(color: context.colors.success),
      ),
    ),
  );
}

/// One-of-many choice, such as All, Unlocked and Locked.
class AppChoiceChips<T> extends StatelessWidget {
  const AppChoiceChips({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        for (final MapEntry(:key, :value) in options.entries)
          Semantics(
            inMutuallyExclusiveGroup: true,
            button: true,
            selected: key == selected,
            child: InkWell(
              borderRadius: AppRadii.medium,
              onTap: () => onSelected(key),
              // The visible chip is smaller than its touch area.
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.touchTarget,
                  minWidth: AppSizes.touchTarget,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: AnimatedContainer(
                    duration: AppMotion.quick(context),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: key == selected ? c.brandEnd : c.surface,
                      borderRadius: AppRadii.medium,
                      border: Border.all(
                        color: key == selected ? c.brandText : c.controlBorder,
                      ),
                    ),
                    child: Text(
                      value,
                      style: context.text.titleSmall?.copyWith(
                        color: key == selected ? c.onBrand : c.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A card led by an icon, for lists of things with a name and one detail.
class IconCard extends StatelessWidget {
  const IconCard({
    required this.icon,
    required this.title,
    required this.body,
    this.trailing,
    this.onTap,
    this.color,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      onTap: onTap,
      color: color,
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.levelSurface,
              borderRadius: AppRadii.medium,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Icon(icon, color: c.brandText),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium),
                Text(
                  body,
                  style: context.text.bodyMedium?.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
          if (onTap != null) Icon(AppIcons.forward, color: c.textSecondary),
        ],
      ),
    );
  }
}
