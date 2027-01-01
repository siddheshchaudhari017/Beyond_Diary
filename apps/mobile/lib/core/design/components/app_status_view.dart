import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Centred loading, empty and error messages.
class AppStatusView extends StatelessWidget {
  const AppStatusView.loading({super.key})
    : _kind = _Kind.loading,
      art = null,
      picture = null,
      icon = null,
      title = null,
      body = null,
      actionLabel = null,
      onAction = null;

  const AppStatusView.empty({
    this.icon,
    this.art,
    this.picture,
    required String this.title,
    this.body,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : assert(
         icon != null || art != null || picture != null,
         'Give an icon or a picture',
       ),
       _kind = _Kind.empty;

  /// Say what failed in [title] and what the user can do in [body].
  const AppStatusView.error({
    required String this.title,
    required Future<void> Function() onRetry,
    this.body,
    super.key,
  }) : _kind = _Kind.error,
       icon = AppIcons.error,
       art = null,
       picture = null,
       actionLabel = null,
       onAction = onRetry;

  final _Kind _kind;
  final IconData? icon;

  /// Shown instead of the icon.
  final AppArt? art;

  /// Something living instead of the icon, such as the user's character.
  final Widget? picture;
  final String? title;
  final String? body;
  final String? actionLabel;
  final Future<void>? Function()? onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    if (_kind == _Kind.loading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: CircularProgressIndicator(
            color: c.brandText,
            semanticsLabel: l10n.stateLoading,
          ),
        ),
      );
    }
    final isError = _kind == _Kind.error;
    return Semantics(
      container: true,
      liveRegion: isError,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (picture case final picture?)
                SizedBox(height: 210, child: picture)
              else if (art != null)
                AppArtwork(art!, width: 240, height: 200)
              else
                Icon(icon, size: 40, color: isError ? c.error : c.brandText),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title!,
                style: context.text.titleLarge,
                textAlign: TextAlign.center,
              ),
              if (body != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  body!,
                  style: context.text.bodyMedium?.copyWith(
                    color: c.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (onAction != null) ...[
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: actionLabel ?? l10n.actionRetry,
                  style: AppButtonStyle.secondary,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum _Kind { loading, empty, error }
