import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_picker.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/features/capture/capture.dart';
import 'package:beyond_diary/features/capture/capture_views.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

extension PromptText on Prompt {
  String label(AppLocalizations l10n) => switch (this) {
    Prompt.smile => l10n.promptSmile,
    Prompt.toughest => l10n.promptToughest,
    Prompt.learned => l10n.promptLearned,
  };
}

/// Where a new entry starts.
class CapturePage extends ConsumerWidget {
  const CapturePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(draftProvider).value;
    return DailyPromptView(
      prompts: [for (final prompt in Prompt.values) prompt.label(l10n)],
      draft: draft == null || draft.isBlank ? null : _DraftCard(draft),
      onPrompt: (index) => context.push(
        '${AppRoutes.captureText}?prompt=${Prompt.values[index].name}',
      ),
      onStart: () async {
        final route = await showAppPicker(
          context,
          title: l10n.promptChoose,
          options: {
            AppRoutes.captureVoice: l10n.promptSpeak,
            AppRoutes.captureText: l10n.promptType,
          },
          icons: const {
            AppRoutes.captureVoice: AppIcons.microphone,
            AppRoutes.captureText: AppIcons.edit,
          },
          selected: '',
        );
        if (route != null && context.mounted) await context.push(route);
      },
    );
  }
}

class _DraftCard extends StatelessWidget {
  const _DraftCard(this.draft);

  final Draft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final voice = draft.voice;
    return AppCard(
      color: context.colors.warningSurface,
      onTap: () => context.push(
        voice == null ? AppRoutes.captureText : AppRoutes.capturePreview,
      ),
      child: Row(
        children: [
          Icon(
            voice == null ? AppIcons.edit : AppIcons.recording,
            color: context.colors.warning,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.draftTitle, style: context.text.titleMedium),
                Text(
                  voice != null
                      ? l10n.draftVoice(clock(voice.length))
                      : [
                          draft.text,
                          ...draft.answers.values,
                        ].firstWhere((text) => text.trim().isNotEmpty).trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(l10n.draftContinue, style: context.text.titleSmall),
        ],
      ),
    );
  }
}
