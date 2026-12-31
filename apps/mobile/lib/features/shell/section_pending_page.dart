import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// Honest stand-in for a section that a later sprint delivers.
class SectionPendingPage extends StatelessWidget {
  const SectionPendingPage({
    required this.title,
    required this.icon,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: title,
      children: [
        AppStatusView.empty(
          icon: icon,
          title: l10n.sectionPendingTitle,
          body: l10n.sectionPendingBody,
          actionLabel: actionLabel,
          onAction: onAction == null
              ? null
              : () {
                  onAction!();
                  return null;
                },
        ),
      ],
    );
  }
}
