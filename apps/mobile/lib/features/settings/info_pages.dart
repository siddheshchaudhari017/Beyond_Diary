import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Short sections of text.
class _InfoPage extends StatelessWidget {
  const _InfoPage({
    required this.title,
    required this.sections,
    this.footer = const [],
  });

  final String title;
  final Map<String, String> sections;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) => AppPage(
    title: title,
    children: [
      for (final MapEntry(:key, :value) in sections.entries) ...[
        Semantics(
          header: true,
          child: Text(key, style: context.text.titleMedium),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
      ...footer,
    ],
  );
}

/// The facts required by the privacy document, section 7. The final legal text
/// is still to be written.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InfoPage(
      title: l10n.privacyTitle,
      sections: {
        l10n.privacyAiTitle: l10n.privacyAiBody,
        l10n.privacyStorageTitle: l10n.privacyStorageBody,
        l10n.privacyReviewTitle: l10n.privacyReviewBody,
        l10n.privacyRemindersTitle: l10n.privacyRemindersBody,
        l10n.privacyPremiumTitle: l10n.privacyPremiumBody,
      },
    );
  }
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InfoPage(
      title: l10n.helpTitle,
      sections: {
        l10n.helpCodeTitle: l10n.helpCodeBody,
        l10n.helpPasswordTitle: l10n.helpPasswordBody,
        l10n.helpThemeTitle: l10n.helpThemeBody,
      },
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InfoPage(
      title: l10n.aboutTitle,
      sections: {l10n.appName: l10n.aboutBody},
      footer: [
        AppListRow(
          icon: AppIcons.licences,
          label: l10n.aboutLicences,
          onTap: () =>
              showLicensePage(context: context, applicationName: l10n.appName),
        ),
      ],
    );
  }
}
