import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/motion.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

enum AppButtonStyle { primary, secondary, tonal, gold, text }

/// The app's button.
///
/// When [onPressed] returns a future, the button shows progress and ignores
/// further taps until it finishes. It never reports success itself: the caller
/// does that once the work has really completed.
class AppButton extends StatefulWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.style = AppButtonStyle.primary,
    this.icon,
    this.iconAtEnd = false,
    this.loading = false,
    super.key,
  });

  final String label;

  /// Shows progress for work started elsewhere, such as the keyboard's done key.
  final bool loading;

  /// Null disables the button.
  final Future<void>? Function()? onPressed;
  final AppButtonStyle style;
  final IconData? icon;

  /// Leads on to another page.
  final bool iconAtEnd;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;
  bool _touched = false;

  bool get _pending => _pressed || widget.loading;

  Future<void> _press() async {
    if (_pending) return;
    final work = widget.onPressed?.call();
    if (work == null) return;
    setState(() => _pressed = true);
    try {
      await work;
    } finally {
      if (mounted) setState(() => _pressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = widget.onPressed != null;
    final primary = widget.style == AppButtonStyle.primary;
    final foreground = !enabled
        ? c.textSecondary
        : primary
        ? c.onBrand
        : widget.style == AppButtonStyle.gold
        ? AppColors.onGold
        : c.brandText;

    return Semantics(
      button: true,
      enabled: enabled && !_pending,
      liveRegion: _pending,
      label: widget.label,
      value: _pending ? AppLocalizations.of(context).stateLoading : null,
      excludeSemantics: true,
      onTap: enabled && !_pending ? _press : null,
      child: PressScale(
        pressed: _touched,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadii.large,
            boxShadow: primary && enabled ? c.brandShadow : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: AppRadii.large,
                gradient: primary && enabled ? c.brandGradient : null,
                color: switch (widget.style) {
                  AppButtonStyle.primary => enabled ? null : c.surfaceMuted,
                  AppButtonStyle.secondary => c.surface,
                  AppButtonStyle.tonal => c.surfaceMuted,
                  AppButtonStyle.gold =>
                    enabled ? AppColors.gold : c.surfaceMuted,
                  AppButtonStyle.text => null,
                },
                border: widget.style == AppButtonStyle.secondary
                    ? Border.all(color: enabled ? c.controlBorder : c.border)
                    : null,
              ),
              child: InkWell(
                borderRadius: AppRadii.large,
                onTap: enabled && !_pending ? _press : null,
                onHighlightChanged: (touched) =>
                    setState(() => _touched = touched),
                focusColor: foreground.withValues(alpha: 0.2),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: widget.style == AppButtonStyle.text
                        ? AppSizes.touchTarget
                        : AppSizes.button,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: widget.style == AppButtonStyle.text
                          ? MainAxisSize.min
                          : MainAxisSize.max,
                      children: [
                        if (_pending)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: AppSpacing.sm,
                            ),
                            child: SizedBox.square(
                              dimension: AppSizes.iconSmall,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: foreground,
                              ),
                            ),
                          )
                        else if (widget.icon != null && !widget.iconAtEnd)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: AppSpacing.sm,
                            ),
                            child: Icon(
                              widget.icon,
                              size: AppSizes.iconSmall,
                              color: foreground,
                            ),
                          ),
                        Flexible(
                          child: Text(
                            widget.label,
                            textAlign: TextAlign.center,
                            style: context.text.labelLarge?.copyWith(
                              color: foreground,
                            ),
                          ),
                        ),
                        if (widget.icon != null && widget.iconAtEnd)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: AppSpacing.sm,
                            ),
                            child: Icon(
                              widget.icon,
                              size: AppSizes.iconSmall,
                              color: foreground,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon-only control. [label] is read aloud and shown on long press.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Set only for icons that switch on and off.
  final bool? selected;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: selected,
    child: IconButton(
      icon: Icon(icon),
      tooltip: label,
      onPressed: onPressed,
      color: selected ?? false
          ? context.colors.highlight
          : context.colors.textPrimary,
      constraints: const BoxConstraints(
        minWidth: AppSizes.touchTarget,
        minHeight: AppSizes.touchTarget,
      ),
    ),
  );
}
